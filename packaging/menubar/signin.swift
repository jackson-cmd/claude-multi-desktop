// Claude Code's sign-in in each account. Claude Desktop gets Claude Code a long-lived token of its own from claude.ai,
// and claude.ai hands one out only while the account's sign-in is recent. Once the sign-in is too old for that, Claude
// keeps asking the person to sign in again. Sometimes claude.ai first wants the person to approve Claude in a new Code
// session; if nobody does within a day or two, the sign-in turns too old and Claude asks to sign in again after all.
// Claude shows this only in its own log (~/Library/Logs/Claude/main*.log, which every account writes to), so this file
// reads that log, and each account's sign-in date from its Cookies database (the date only, never the cookie's value).
// The menu bar then marks the account in red, says what to do, and opens a new Code session at the right moment.
import AppKit
import SQLite3
import UserNotifications

enum CodeSignIn: Equatable {
    case fine
    case signInAgain(since: Date)   // the sign-in is too old for Claude Code: sign in again in that account's window
    case approve(since: Date)       // claude.ai wants the person to approve Claude in a new Code session, soon
    case finishing(since: Date)     // signed in again; a new Code session lets Claude get its token

    /// Something the user has to do now; .finishing only says what happens next.
    var needsAction: Bool {
        switch self {
        case .signInAgain, .approve: return true
        case .fine, .finishing: return false
        }
    }
    var kind: String {
        switch self {
        case .fine: return "fine"
        case .signInAgain: return "signin"
        case .approve: return "approve"
        case .finishing: return "finishing"
        }
    }
    var since: Date? {
        switch self {
        case .fine: return nil
        case .signInAgain(let d), .approve(let d), .finishing(let d): return d
        }
    }
    /// The part of an account's line in the menu that says what Claude Code needs.
    var menuNote: String? {
        switch self {
        case .fine: return nil
        case .signInAgain: return L("Claude Code needs you to sign in again")
        case .approve: return L("Claude Code waits for you to approve Claude")
        case .finishing: return L("signed in again, a new Code session finishes it")
        }
    }
}

/// What Claude's log says about Claude Code's sign-ins. Each refresh reads only what was added to the log files since
/// the last one; a file is known by its inode, so a log Claude renames when it starts a new one is not read twice.
final class CodeSignInWatch {
    enum Kind { case stale, approval, attempt, made }
    struct Event: Hashable {
        let time: Date
        let kind: Kind
        let account: String     // "" when the line names only the organization
        let org: String
    }
    struct Who { let account: String; let org: String; let seen: Date }

    private(set) var events: [Event] = []
    private var known = Set<Event>()
    private var read: [UInt64: UInt64] = [:]                 // inode → bytes read so far
    private var lastAttempt: [UInt64: (org: String, time: Date)] = [:]
    private(set) var who: [String: Who] = [:]                // account folder → whose account it holds

    static var home: String { ProcessInfo.processInfo.environment["HOME"] ?? NSHomeDirectory() }
    static var logDir: String { home + "/Library/Logs/Claude" }

    private static let uuid = "[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}"
    private static let cacheKey = try! NSRegularExpression(pattern: "cacheKey=acct:(\(uuid))\\|[^:]*:(\(uuid))")
    private static let orgId = try! NSRegularExpression(pattern: "orgId=(\(uuid))")
    private static let sessionsFrom = try! NSRegularExpression(
        pattern: "persisted sessions from (.+)/(?:claude-code-sessions|local-agent-mode-sessions)/(\(uuid))/(\(uuid))")
    private static let stamp: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone.current
        f.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return f
    }()

    /// Read what Claude added to its log since the last call.
    func update() {
        let fm = FileManager.default
        guard let names = try? fm.contentsOfDirectory(atPath: Self.logDir) else { return }
        for name in names where name.hasPrefix("main") && name.hasSuffix(".log") {
            let mid = name.dropFirst(4).dropLast(4)
            guard mid.allSatisfy({ $0.isNumber }) else { continue }    // main.log, main1.log, …
            let path = Self.logDir + "/" + name
            guard let attrs = try? fm.attributesOfItem(atPath: path),
                  let inode = (attrs[.systemFileNumber] as? NSNumber)?.uint64Value,
                  let size = (attrs[.size] as? NSNumber)?.uint64Value else { continue }
            var from = read[inode] ?? 0
            if size < from { from = 0 }     // the file was cut short: read it again
            guard size > from, let h = FileHandle(forReadingAtPath: path) else { continue }
            defer { try? h.close() }
            h.seek(toFileOffset: from)
            let data = h.readDataToEndOfFile()
            guard let end = data.lastIndex(of: 10) else { continue }    // only whole lines
            read[inode] = from + UInt64(end - data.startIndex + 1)
            parse(Data(data[data.startIndex...end]), inode: inode)
        }
        // Forget what is too old to matter.
        let cutoff = Date().addingTimeInterval(-45 * 86400)
        if events.contains(where: { $0.time < cutoff }) {
            events.removeAll { $0.time < cutoff }
            known = Set(events)
        }
    }

    private func first(_ re: NSRegularExpression, _ s: String) -> [String]? {
        let ns = s as NSString
        guard let m = re.firstMatch(in: s, range: NSRange(location: 0, length: ns.length)) else { return nil }
        return (1..<m.numberOfRanges).map { ns.substring(with: m.range(at: $0)) }
    }

    private func add(_ e: Event) {
        if known.insert(e).inserted { events.append(e) }
    }

    private static let keys = ["session_stale_relogin", "(approval_needed)", "performing fresh /authorize for orgId=",
                               "the everyday token was made:", "handed rotated Code-tab token to", "obtained new token for orgId=",
                               "persisted sessions from "].map { Data($0.utf8) }

    /// The lines of this text that hold one of the keys, in order. The logs run to tens of megabytes and only a few
    /// hundred lines matter, so the bytes are searched first and only the lines found are made into strings.
    private static func lines(_ data: Data) -> [String] {
        var spans = Set<Range<Int>>()
        data.withUnsafeBytes { (buf: UnsafeRawBufferPointer) in
            guard let base = buf.baseAddress else { return }
            let n = buf.count
            for key in keys {
                key.withUnsafeBytes { (k: UnsafeRawBufferPointer) in
                    var at = 0
                    while at < n, let hit = memmem(base + at, n - at, k.baseAddress!, k.count) {
                        let i = base.distance(to: UnsafeRawPointer(hit))
                        var start = i, end = i
                        while start > 0 && buf[start - 1] != 10 { start -= 1 }
                        while end < n && buf[end] != 10 { end += 1 }
                        spans.insert(start..<end)
                        at = end + 1
                    }
                }
            }
        }
        return spans.sorted { $0.lowerBound < $1.lowerBound }.map {
            String(decoding: data[(data.startIndex + $0.lowerBound)..<(data.startIndex + $0.upperBound)], as: UTF8.self)
        }
    }

    private func parse(_ data: Data, inode: UInt64) {
        for line in Self.lines(data) {
            let stale = line.contains("session_stale_relogin")
            let approval = line.contains("(approval_needed)")
            let attempt = line.contains("performing fresh /authorize for orgId=")
            // Either line says Claude got Claude Code's token; the second comes right after a sign-in.
            let made = line.contains("the everyday token was made:") || line.contains("handed rotated Code-tab token to")
            let obtained = line.contains("obtained new token for orgId=")     // names the organization
            let where_ = line.contains("persisted sessions from ")
            guard stale || approval || attempt || made || obtained || where_, line.count > 19,
                  let time = Self.stamp.date(from: String(line.prefix(19))) else { continue }
            let s = line
            if stale {
                if let m = first(Self.cacheKey, s) {
                    add(Event(time: time, kind: .stale, account: m[0], org: m[1]))
                } else if s.contains("fresh exchange failed"), let m = first(Self.orgId, s) {
                    add(Event(time: time, kind: .stale, account: "", org: m[0]))
                }
            } else if approval, s.contains("fresh exchange failed"), let m = first(Self.orgId, s) {
                add(Event(time: time, kind: .approval, account: "", org: m[0]))
            } else if attempt, let m = first(Self.orgId, s) {
                add(Event(time: time, kind: .attempt, account: "", org: m[0]))
                lastAttempt[inode] = (m[0], time)
            } else if obtained, let m = first(Self.orgId, s) {
                add(Event(time: time, kind: .made, account: "", org: m[0]))
            } else if made, let a = lastAttempt[inode], time.timeIntervalSince(a.time) < 120 {
                add(Event(time: time, kind: .made, account: "", org: a.org))
            } else if where_, let m = first(Self.sessionsFrom, s) {
                let folder = m[0].replacingOccurrences(of: "<home>", with: Self.home)
                if (who[folder]?.seen ?? .distantPast) <= time { who[folder] = Who(account: m[1], org: m[2], seen: time) }
            }
        }
    }

    /// When this account folder's current sign-in was made: the creation date of its claude.ai session cookie. Only
    /// the date is read, never the cookie's value, so no keychain access is needed.
    static func signedInAt(folder: String) -> Date? {
        let path = folder + "/Cookies"
        guard FileManager.default.fileExists(atPath: path),
              let encoded = path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else { return nil }
        var db: OpaquePointer?
        guard sqlite3_open_v2("file:\(encoded)?immutable=1", &db, SQLITE_OPEN_READONLY | SQLITE_OPEN_URI, nil) == SQLITE_OK
        else { sqlite3_close(db); return nil }
        defer { sqlite3_close(db) }
        var st: OpaquePointer?
        defer { sqlite3_finalize(st) }
        let sql = "SELECT creation_utc FROM cookies WHERE name = 'sessionKey' AND host_key IN ('.claude.ai', 'claude.ai') " +
            "ORDER BY creation_utc DESC LIMIT 1"
        guard sqlite3_prepare_v2(db, sql, -1, &st, nil) == SQLITE_OK, sqlite3_step(st) == SQLITE_ROW else { return nil }
        let micros = sqlite3_column_int64(st, 0)    // microseconds since 1601, as Chromium keeps them
        guard micros > 0 else { return nil }
        return Date(timeIntervalSince1970: Double(micros) / 1_000_000 - 11_644_473_600)
    }

    /// What Claude Code in this account folder needs now. Only what Claude logged after the current sign-in counts:
    /// signing in again clears everything before it.
    func state(folder: String, now: Date = Date()) -> CodeSignIn { status(folder: folder, now: now).state }

    /// The state, and whether the log shows that Claude got Claude Code's token after the current sign-in.
    func status(folder: String, now: Date = Date()) -> (state: CodeSignIn, confirmed: Bool) {
        guard let w = who[folder] else { return (.fine, false) }
        let signedIn = Self.signedInAt(folder: folder) ?? .distantPast
        let mine = events.filter { $0.org == w.org || (!$0.account.isEmpty && $0.account == w.account) }
        let after = mine.filter { $0.time >= signedIn }.sorted { $0.time < $1.time }
        if let s = after.first(where: { $0.kind == .stale }) { return (.signInAgain(since: s.time), false) }
        let lastMade = after.last { $0.kind == .made }?.time
        // An attempt that two minutes passed without a refusal counts as done: Claude got its token.
        let refusals = after.filter { $0.kind == .approval }.map { $0.time }
        let lastGood = after.filter { e in
            e.kind == .attempt && now.timeIntervalSince(e.time) > 120 &&
                !refusals.contains { $0 >= e.time && $0.timeIntervalSince(e.time) < 120 }
        }.last?.time
        let done = [lastMade, lastGood].compactMap { $0 }.max()
        if let a = refusals.last, done.map({ $0 < a }) ?? true {
            return (.approve(since: refusals.first { $0 > (done ?? .distantPast) } ?? a), false)
        }
        // Signed in again after Claude had refused: Claude gets its token when a Code session next needs one. After a
        // day without a word about it in the log, stop saying so.
        if done == nil, signedIn != .distantPast, now.timeIntervalSince(signedIn) < 86400,
           mine.contains(where: { ($0.kind == .stale || $0.kind == .approval) && $0.time < signedIn }) {
            return (.finishing(since: signedIn), false)
        }
        return (.fine, done != nil)
    }
}

// MARK: - The menu bar's part

extension Controller: UNUserNotificationCenterDelegate {
    /// Whether the menu bar tells the user when Claude Code needs a new sign-in (on at first).
    var watchCodeSignIn: Bool {
        get { prefs.object(forKey: "watchCodeSignIn") as? Bool ?? true }
        set { prefs.set(newValue, forKey: "watchCodeSignIn") }
    }

    /// Whether to put this account in front of the user: Claude Code needs a sign-in or an approval there, and the
    /// account is open. A closed account needs nothing until it opens, and then it is shown.
    func codeNeedsYou(_ a: Account) -> Bool { a.isOpen && codeState[a.folder]?.needsAction == true }

    /// Notifications need a real app bundle; the --print- test runs have none.
    static var canNotify: Bool { Bundle.main.bundleIdentifier != nil && !testRun }

    func startCodeSignInNotifications() {
        guard Controller.canNotify else { return }
        let c = UNUserNotificationCenter.current()
        c.delegate = self
        c.requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    /// Called after every refresh with the new states: tell the user about each change once, and open a new Code
    /// session when an account was just signed in again, so that Claude gets its token while the user is there.
    func noticeCodeSignIn(old: [String: CodeSignIn], new: [String: CodeSignIn], confirmed: Set<String>) {
        guard watchCodeSignIn else { return }
        var told = prefs.stringArray(forKey: "codeSignInTold") ?? []     // oldest first
        for a in snap.accounts {
            let now = new[a.folder] ?? .fine
            let before = old[a.folder]
            if case .finishing = now, before != nil, before?.kind != "finishing", a.isOpen {
                openCodeSession(a, reason: "finishing", auto: true)
            }
            if now == .fine {
                if let b = before, b != .fine, confirmed.contains(a.folder) {
                    tell(a, L("Claude Code in \(a.title) is signed in"), L("Nothing more to do for it."), kind: "fine")
                }
                continue
            }
            // Nothing to tell about a closed account; it is told when it opens.
            guard let since = now.since, a.isOpen else { continue }
            let key = "\(a.folder)|\(now.kind)|\(Int(since.timeIntervalSince1970))"
            guard !told.contains(key) else { continue }
            told.append(key)
            switch now {
            case .signInAgain:
                tell(a, L("\(a.title): sign in again for Claude Code"),
                     L("claude.ai says this sign-in is too old for Claude Code. Click to open the account; sign in ",
                     "again there, and this app opens a new Code session for you afterwards."), kind: "signin")
            case .approve:
                tell(a, L("\(a.title): approve Claude now"),
                     L("claude.ai wants you to approve Claude in a new Code session. Do it soon: after a day or two the ",
                     "sign-in counts as too old and you have to sign in again. Click to open a new Code session."),
                     kind: "approve")
            default:
                break
            }
        }
        prefs.set(Array(told.suffix(60)), forKey: "codeSignInTold")     // the newest 60
    }

    /// A macOS notification about an account; clicking it does what it says. Falls back to the menu bar's own note.
    func tell(_ a: Account, _ title: String, _ text: String, kind: String) {
        guard Controller.canNotify else { print("notify: \(title) | \(text)"); return }
        let c = UNUserNotificationCenter.current()
        c.getNotificationSettings { [weak self] s in
            DispatchQueue.main.async {
                guard let self = self else { return }
                guard s.authorizationStatus == .authorized || s.authorizationStatus == .provisional else {
                    self.notify(title, text)
                    return
                }
                let n = UNMutableNotificationContent()
                n.title = title
                n.body = text
                n.sound = kind == "fine" ? nil : .default
                n.userInfo = ["folder": a.folder, "kind": kind]
                c.add(UNNotificationRequest(identifier: "code-signin-\(a.folder)", content: n, trigger: nil))
            }
        }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler done: @escaping (UNNotificationPresentationOptions) -> Void) {
        done([.banner, .sound])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler done: @escaping () -> Void) {
        let info = response.notification.request.content.userInfo
        let folder = info["folder"] as? String ?? "", kind = info["kind"] as? String ?? ""
        DispatchQueue.main.async { [weak self] in
            guard let self = self, let a = self.snap.accounts.first(where: { $0.folder == folder }) else { return }
            switch kind {
            case "signin": self.signInAgain(a)
            case "approve": self.openCodeSession(a, reason: "approve")
            default: self.openOrFront(a)
            }
        }
        done()
    }

    @objc func signInAgainFromMenu(_ sender: NSMenuItem) {
        guard let a = account(sender) else { return }
        signInAgain(a)
    }

    @objc func approveFromMenu(_ sender: NSMenuItem) {
        guard let a = account(sender) else { return }
        openCodeSession(a, reason: "approve")
    }

    /// Bring the account's window forward on its Code tab, where Claude offers to sign in again; wait for the new
    /// sign-in, then open a new Code session there, so that claude.ai can ask for the approval while the user is there.
    func signInAgain(_ a: Account) {
        let before = CodeSignInWatch.signedInAt(folder: a.folder) ?? .distantPast
        let ask = NSAlert()
        ask.messageText = L("Sign in again to \(a.title)")
        ask.informativeText = L("Its window comes forward on the Code tab. Use the sign-in Claude offers there. If ",
            "it offers none, click the account name at the bottom left, then Log out, and log in again; logging out ",
            "stops the account's running Code sessions, so do it when they are done.\n\nContinue with your email ",
            "address (not Continue with Google). The email holds only a link: open it on ",
            "your phone, by pasting the link into the browser's address bar, and the page shows a code. Type that ",
            "code into this window. A link clicked on this Mac goes to whichever Claude window macOS picks, which ",
            "may be another account's.\n\nOnce you are signed in, this app opens a new Code session in that window. ",
            "If Claude then asks you to approve it, click Approve right away; Claude Code needs nothing more after that.")
        ask.addButton(withTitle: L("Open \(a.title)"))
        ask.addButton(withTitle: L("Cancel"))
        NSApp.activate(ignoringOtherApps: true)
        guard ask.runModal() == .alertFirstButtonReturn else { return }
        openOrFront(a)
        DispatchQueue.main.asyncAfter(deadline: .now() + (a.isOpen ? 0.8 : 8)) { [weak self] in
            guard let self = self, let now = self.snap.accounts.first(where: { $0.folder == a.folder }) else { return }
            _ = self.pressInAccount(now, ["Go", "Code"])
        }
        signInWatch?.invalidate()
        let started = Date()
        signInWatch = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] t in
            guard let self = self else { t.invalidate(); return }
            let signed = (CodeSignInWatch.signedInAt(folder: a.folder) ?? .distantPast) > before
            let gaveUp = Date().timeIntervalSince(started) > 20 * 60
            guard signed || gaveUp else { return }
            t.invalidate()
            self.signInWatch = nil
            guard signed else { return }
            // Give Claude a moment to load the account again after the sign-in.
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
                guard let self = self, let now = self.snap.accounts.first(where: { $0.folder == a.folder }) else { return }
                self.openCodeSession(now, reason: "finishing")
                self.refresh()
            }
        }
    }

    /// Open a new Code session in this account's window by pressing its own menus (Go ▸ Code, then File ▸ New Session),
    /// which needs Accessibility access. Without it, the window comes forward and the user is told what to click.
    func openCodeSession(_ a: Account, reason: String, auto: Bool = false) {
        if testRun { print("open code session: \(a.title) (\(reason)\(auto ? ", by itself" : ""))"); return }
        // The sign-in watch and the refresh after it can both get here for one sign-in: one session is enough.
        if let last = codeSessionOpened[a.folder], Date().timeIntervalSince(last) < 120 { return }
        let then = L("If Claude asks you to approve it, click Approve right away.")
        guard a.isOpen, let pid = a.pids.first else {
            openOrFront(a)
            notify(L("Open a new Code session"), L("Once \(a.title) is open, start a new session on its Code tab. \(then)"))
            return
        }
        let trusted = auto ? AXIsProcessTrusted() :
            AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        guard trusted else {
            let how = L("Click Code in the \(a.title) window, then New Session. \(then)")
            if auto {
                tell(a, L("Start a new Code session in \(a.title)"), how, kind: "approve")
            } else {
                openOrFront(a)
                alert(L("Start a new Code session in \(a.title)"),
                      L("To do it for you, this app needs Accessibility access: System Settings → Privacy & Security → ",
                      "Accessibility → turn on Claude Multi Desktop Bar.\n\nFor now: \(how)"))
            }
            return
        }
        codeSessionOpened[a.folder] = Date()
        openOrFront(a)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            guard let self = self else { return }
            let onCode = pressMenuPath(pid: pid, ["Go", "Code"])
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
                guard let self = self else { return }
                let ok = onCode && pressMenuPath(pid: pid, ["File", "New Session"])
                self.notify(ok ? L("New Code session in \(a.title)") : L("Start a new Code session in \(a.title)"),
                            ok ? then : L("Click Code in its window, then New Session. \(then)"))
                for delay in [20.0, 60, 150, 300] {
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in self?.refresh() }
                }
            }
        }
    }

    /// Press a menu item of an open account's Claude, if this app may (Accessibility); false when it could not.
    func pressInAccount(_ a: Account, _ path: [String]) -> Bool {
        guard let pid = a.pids.first, AXIsProcessTrusted() else { return false }
        return pressMenuPath(pid: pid, path)
    }
}

/// Press the item at this path of app PID's menu bar, such as ["File", "New Session"]; titles must match exactly.
func pressMenuPath(pid: pid_t, _ path: [String]) -> Bool {
    func attr(_ e: AXUIElement, _ name: String) -> CFTypeRef? {
        var v: CFTypeRef?
        return AXUIElementCopyAttributeValue(e, name as CFString, &v) == .success ? v : nil
    }
    func kids(_ e: AXUIElement) -> [AXUIElement] { attr(e, kAXChildrenAttribute) as? [AXUIElement] ?? [] }
    guard !path.isEmpty, let bar = attr(AXUIElementCreateApplication(pid), kAXMenuBarAttribute) else { return false }
    // swiftlint:disable:next force_cast
    var here = bar as! AXUIElement
    for (i, title) in path.enumerated() {
        // The menu bar's children are its items; below them, each item holds one menu whose children are items.
        let options = i == 0 ? kids(here) : kids(here).flatMap { kids($0) }
        guard let next = options.first(where: { attr($0, kAXTitleAttribute) as? String == title }) else { return false }
        here = next
    }
    return AXUIElementPerformAction(here, kAXPressAction as CFString) == .success
}
