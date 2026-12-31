// Claude Multi Desktop Bar: a menu bar item for the claude-multi-desktop script bundled inside this app.
// It shows each account's usage (live from claude.ai when turned on, see live.swift; otherwise what Claude Desktop last
// recorded), switches between accounts, lists the Claude Code sessions of every account so that a session's name can be
// copied and given to a session in another account, and installs a downloaded Claude update after quitting every
// account (then reopens them). Its Settings window (settings.swift) adds, renames, restyles and removes accounts.
// Unofficial; not affiliated with Anthropic. https://github.com/jackson-cmd/claude-multi-desktop  ·  MIT License
import AppKit

// MARK: - What the script reports

struct Account {
    let name: String        // the launcher's name ("Work"), the folder's, or "(default)"
    let state: String       // open, closed or broken
    let launcher: String    // path of the launcher app, or "" when none opens this account
    let folder: String
    let pids: [pid_t]
    var colorHex: String    // var: Settings shows a new colour before the script has drawn the icon
    let fiveHour: Int?
    let week: Int?
    let recorded: Date?
    var icon = "letter"     // the launcher's icon style: letter, claude or image
    var ours = false        // this tool made the launcher, so it can rename, restyle or remove it
    var codeHome = ""       // its own Claude Code folder, "" when it uses the shared ~/.claude

    var color: NSColor { claudeColor(fromHex: colorHex) }

    var isOpen: Bool { state == "open" }
    var title: String { name == "(default)" ? "Claude" : "Claude \(name)" }
    /// Claude records usage now and then (when it starts, for one); older figures are shown dimmed in the menu bar.
    var isFresh: Bool { recorded.map { Date().timeIntervalSince($0) < 3 * 3600 } ?? false }
}

/// A running Claude Code session. Its name is its address: another session messages it by that name.
struct Peer {
    let folder: String      // the account folder it belongs to, "" when no account recorded it
    let account: String     // the script's label for that account: Work, default, terminal or ?
    let status: String      // busy or idle
    let name: String
    var pid: pid_t = 0      // the session's process, which a hard usage limit pauses (limits.swift)
    var separate = false    // its account has a Claude Code of its own, so only that account's sessions reach it
    /// Sessions that see each other: those of one separate account, or all the others.
    var circle: String { separate ? folder : "" }

    /// What ⌥-click copies: a request that another session take over this one's work. It stays English in every
    /// language: it is the sentence the manual teaches, and Claude reads it.
    var takeOver: String { "Take over from \(name): ask it where it stopped, tell it to stop, then continue." }
}

func parsePeers(_ text: String) -> [Peer] {
    text.split(separator: "\n", omittingEmptySubsequences: true).compactMap { line in
        let f = line.components(separatedBy: "\t")
        guard f.first == "session", f.count >= 5 else { return nil }
        var p = Peer(folder: f[1], account: f[2], status: f[3], name: f[4])
        if f.count >= 6, let pid = Int32(f[5]) { p.pid = pid }
        if f.count >= 7 { p.separate = f[6] == "1" }
        return p
    }
}

struct Snapshot {
    var claudePath = ""
    var version = ""
    var update = ""         // version of an update Claude has downloaded, "" when none
    var accounts: [Account] = []
    var peers: [Peer] = []
    var problem: String?
}

/// The order the user dragged the accounts into in Settings. Accounts it does not list keep the script's order, after
/// the listed ones, so a new account comes last.
enum AccountOrder {
    static let key = "accountOrder"

    static func apply(_ accounts: [Account]) -> [Account] {
        let saved = prefs.stringArray(forKey: key) ?? []
        var rank: [String: Int] = [:]
        for (i, f) in saved.enumerated() where rank[f] == nil { rank[f] = i }
        return accounts.enumerated().sorted { x, y in
            let rx = rank[x.element.folder] ?? Int.max, ry = rank[y.element.folder] ?? Int.max
            return rx != ry ? rx < ry : x.offset < y.offset
        }.map { $0.element }
    }
}

func claudeColor(fromHex hex: String) -> NSColor {
    guard hex.count == 6, let n = Int(hex, radix: 16) else { return .systemGray }
    return NSColor(srgbRed: CGFloat((n >> 16) & 255) / 255, green: CGFloat((n >> 8) & 255) / 255,
                   blue: CGFloat(n & 255) / 255, alpha: 1)
}

func parseStatus(_ text: String) -> Snapshot {
    var snap = Snapshot()
    for line in text.split(separator: "\n", omittingEmptySubsequences: true) {
        let f = line.components(separatedBy: "\t")
        if f.first == "claude", f.count >= 4 {
            snap.claudePath = f[1]; snap.version = f[2]; snap.update = f[3]
        } else if f.first == "account", f.count >= 10 {
            var a = Account(
                name: f[1], state: f[2], launcher: f[3], folder: f[4],
                pids: f[5].split(separator: " ").compactMap { pid_t($0) },
                colorHex: f[6], fiveHour: Int(f[7]), week: Int(f[8]),
                recorded: Double(f[9]).map { Date(timeIntervalSince1970: $0) })
            if f.count >= 12 { a.icon = f[10]; a.ours = f[11] == "1" }
            if f.count >= 13 { a.codeHome = f[12] }
            snap.accounts.append(a)
        }
    }
    return snap
}

// MARK: - Running the script

final class Tool {
    let path: String

    init() {
        if let bundled = Bundle.main.path(forResource: "claude-multi-desktop", ofType: nil) {
            path = bundled
        } else {
            let candidates = ["/opt/homebrew/bin", "/usr/local/bin", NSHomeDirectory() + "/.local/bin"]
                .map { $0 + "/claude-multi-desktop" }
            path = candidates.first { FileManager.default.isExecutableFile(atPath: $0) } ?? "claude-multi-desktop"
        }
    }

    /// Runs the script and returns its exit status and everything it printed.
    @discardableResult
    func run(_ args: [String]) -> (status: Int32, output: String) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/bash")
        p.arguments = [path] + args
        var env = ProcessInfo.processInfo.environment
        env["PATH"] = "/usr/bin:/bin:/usr/sbin:/sbin:/opt/homebrew/bin:/usr/local/bin"
        p.environment = env
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = pipe
        p.standardInput = FileHandle.nullDevice
        do { try p.run() } catch { return (127, L("Could not run \(path): \(error.localizedDescription)")) }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return (p.terminationStatus, String(decoding: data, as: UTF8.self))
    }
}

// MARK: - Opening at login

enum LoginItem {
    static let label = "io.github.jackson-cmd.claude-multi-desktop.bar"
    static var plist: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents/\(label).plist")
    }
    static var isOn: Bool { FileManager.default.fileExists(atPath: plist.path) }

    static func set(_ on: Bool) {
        if on {
            let dict: [String: Any] = [
                "Label": label,
                "ProgramArguments": ["/usr/bin/open", "-a", Bundle.main.bundlePath],
                "RunAtLoad": true,
            ]
            try? FileManager.default.createDirectory(at: plist.deletingLastPathComponent(),
                                                     withIntermediateDirectories: true)
            if let data = try? PropertyListSerialization.data(fromPropertyList: dict, format: .xml, options: 0) {
                try? data.write(to: plist)
            }
        } else {
            try? FileManager.default.removeItem(at: plist)
        }
    }
}

// MARK: - The menu bar item

enum BarShows: String, CaseIterable {
    case week, fiveHour, open, icon
    var label: String {
        switch self {
        case .week: return L("Weekly usage")
        case .fiveHour: return L("5-hour usage")
        case .open: return L("Number of open accounts")
        case .icon: return L("Icon only")
        }
    }
}

final class Controller: NSObject, NSApplicationDelegate, NSMenuDelegate {
    /// The name macOS saves the item's place under. When the menu bar is full, macOS hides the items furthest left, and
    /// a new item starts at the far left, so without a saved place this item was the first one hidden.
    static let autosaveName = "ClaudeMultiDesktopBar"

    /// Start at the right end, next to the system items, unless the user has already moved the item (⌘-drag).
    static func placeAtRightEnd() {
        let key = "NSStatusItem Preferred Position \(autosaveName)"
        if UserDefaults.standard.object(forKey: key) == nil { UserDefaults.standard.set(1, forKey: key) }
    }

    let tool = Tool()
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let menu = NSMenu()
    var snap = Snapshot()
    var busy: String?               // "Updating Claude…" while a long command runs
    var flash: String?              // "Copied …" for a few seconds; unlike busy, it blocks nothing
    var timer: Timer?
    var liveTimer: Timer?
    let queue = DispatchQueue(label: "status")
    let liveQueue = DispatchQueue(label: "live")
    var refreshing = false
    var refreshAgain = false        // a refresh was asked for while one ran: run another once it is done
    var building: NSMenu?           // the menu buildMenu() is filling
    var menuOpen = false
    var menuStale = false           // the menu changed shape while it was open: rebuild it once it closes
    var settings: SettingsWindow?
    let live = LiveUsage()
    var liveRunning = false

    var signedIn: [String: Bool] = [:]     // by account folder
    var signInWatch: Timer?
    var seenOpen: [String: Date] = [:]     // account folder → when a refresh last saw it open
    var followingUpdate = false             // asking the script about an account that closed by itself
    let codeWatch = CodeSignInWatch()       // what Claude's log says about Claude Code's sign-ins (signin.swift)
    var codeState: [String: CodeSignIn] = [:]       // by account folder
    var codeSessionOpened: [String: Date] = [:]     // when this app last opened a Code session in an account

    /// Claude closes an idle account to install an update it has downloaded; with this on, every account follows.
    var followClaudeUpdates: Bool {
        get { prefs.object(forKey: "followClaudeUpdates") as? Bool ?? true }
        set { prefs.set(newValue, forKey: "followClaudeUpdates") }
    }
    lazy var usageGuard = UsageGuard(bar: self)     // usage limits per account (limits.swift)
    lazy var updater = Updater(bar: self)           // updates of this app (updater.swift)

    var liveOn: Bool {
        get { prefs.bool(forKey: "liveUsage") }
        set { prefs.set(newValue, forKey: "liveUsage") }
    }

    var barShows: BarShows {
        get { BarShows(rawValue: prefs.string(forKey: "barShows") ?? "") ?? .week }
        set { prefs.set(newValue.rawValue, forKey: "barShows"); drawBar() }
    }

    func applicationDidFinishLaunching(_ note: Notification) {
        item.autosaveName = Controller.autosaveName   // restores the saved place, and keeps a ⌘-drag across restarts
        if let button = item.button {
            button.image = barIcon()
            button.imagePosition = .imageLeading
            button.toolTip = L("Claude accounts")
            button.setAccessibilityLabel("Claude Multi Desktop Bar")
        }
        menu.delegate = self
        menu.autoenablesItems = false
        item.menu = menu
        if LoginItem.isOn { LoginItem.set(true) }   // keep the login item pointing at where this app is now
        refresh()
        if !prefs.bool(forKey: "settingsShown") {
            // The first time, open the window too: a new user who double-clicked the app sees where things are.
            prefs.set(true, forKey: "settingsShown")
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in self?.openSettings() }
        }
        timer = Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in self?.refresh() }
        // Live usage every five minutes; every minute while an account is near a usage limit it has set.
        liveTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.refreshLive(ifOlderThan: self.usageGuard.nearALimit ? 55 : 295)
        }
        HotKey.action = { [weak self] in self?.item.button?.performClick(nil) }
        HotKey.register(Shortcut.load())
        _ = usageGuard
        updater.start()
        startCodeSignInNotifications()
    }

    /// Nothing stays paused once this app is gone, and an update downloaded by itself goes in now.
    func applicationWillTerminate(_ note: Notification) {
        usageGuard.resumeAll()
        updater.installOnQuit()
    }

    func redraw() {
        drawBar()
        buildMenu()
        settings?.reload()
    }

    /// Opening the app again (double-click in Finder, Spotlight, `claude-multi-desktop bar`) opens Settings.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        openSettings()
        return false
    }

    /// Ask claude.ai for every account's usage: every five minutes, and when the menu opens if a minute has passed.
    func refreshLive(ifOlderThan seconds: TimeInterval = 0) {
        guard liveOn, !liveRunning, !snap.accounts.isEmpty else { return }
        if let last = live.lastRun, Date().timeIntervalSince(last) < seconds { return }
        liveRunning = true
        let folders = snap.accounts.map { $0.folder }
        let version = snap.version
        liveQueue.async { [weak self] in
            self?.live.refresh(folders: folders, appVersion: version)
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.liveRunning = false
                self.usageGuard.check()
                self.drawBar(); self.buildMenu()
                self.settings?.reload()
            }
        }
    }

    /// The usage to show for an account: live when turned on and fetched in the last 20 minutes, else as recorded.
    func shown(_ a: Account) -> (fiveHour: Int?, week: Int?, fresh: Bool, live: LiveResult?) {
        if signedIn[a.folder] == false { return (nil, nil, false, nil) }   // logged out: old figures mean nothing
        if liveOn, let r = live.result(a.folder), r.problem == nil, Date().timeIntervalSince(r.fetched) < 20 * 60 {
            return (r.fiveHour?.percent, r.week?.percent, true, r)
        }
        return (a.fiveHour, a.week, a.isFresh, nil)
    }

    /// A small template icon: two stacked windows, one for each account.
    func barIcon() -> NSImage {
        let img = NSImage(size: NSSize(width: 18, height: 16), flipped: false) { _ in
            NSColor.black.setStroke()
            let back = NSBezierPath(roundedRect: NSRect(x: 5.5, y: 5.5, width: 11, height: 9), xRadius: 2, yRadius: 2)
            back.lineWidth = 1.4
            back.stroke()
            NSColor.black.setFill()
            NSBezierPath(roundedRect: NSRect(x: 1, y: 1, width: 12, height: 10), xRadius: 2.2, yRadius: 2.2).fill()
            return true
        }
        img.isTemplate = true
        return img
    }

    func refresh() {
        if refreshing { refreshAgain = true; return }
        refreshing = true
        queue.async { [weak self] in
            guard let self = self else { return }
            let r = self.tool.run(["status", "--tsv"])
            var s = parseStatus(r.output)
            s.accounts = AccountOrder.apply(s.accounts)
            var signed: [String: Bool] = [:]
            for a in s.accounts { signed[a.folder] = LiveUsage.isSignedIn(folder: a.folder) }
            self.codeWatch.update()
            var code: [String: CodeSignIn] = [:]
            var confirmed = Set<String>()
            for a in s.accounts {
                let st = self.codeWatch.status(folder: a.folder)
                code[a.folder] = st.state
                if st.confirmed { confirmed.insert(a.folder) }
            }
            if r.status != 0 || s.claudePath.isEmpty {
                s.problem = r.output.trimmingCharacters(in: .whitespacesAndNewlines)
                    .components(separatedBy: "\n").last ?? L("Claude.app not found")
            }
            // Show the accounts at once: listing the Claude Code sessions takes a second or two more.
            let found = s
            DispatchQueue.main.async {
                var shown = found
                shown.peers = self.snap.peers
                self.snap = shown
                self.signedIn = signed
                let before = self.codeState
                self.codeState = code
                self.noticeCodeSignIn(old: before, new: code, confirmed: confirmed)
                self.followClosedAccounts(found)
                self.drawBar()
                self.buildMenu()
                self.settings?.reload()
            }
            let peers = parsePeers(self.tool.run(["peers", "--tsv"]).output)
            DispatchQueue.main.async {
                self.snap.peers = peers
                self.refreshing = false
                self.usageGuard.check()
                self.drawBar()
                self.buildMenu()
                self.settings?.reload()
                self.refreshLive(ifOlderThan: 300)
                if self.refreshAgain { self.refreshAgain = false; self.refresh() }
            }
        }
    }

    /// Claude installs a downloaded update by closing an account that has sat idle. While another account is open the
    /// update cannot go in, and Claude reopens an account only after an update went in, so that account stayed closed.
    /// Now, when an account closes by itself, the script reads Claude's log; if Claude closed it for an update, the
    /// script quits the other accounts, installs the update and reopens every account, that one too.
    func followClosedAccounts(_ s: Snapshot) {
        let now = Date()
        let openNow = Set(s.accounts.filter { $0.isOpen }.map { $0.folder })
        let closed = s.accounts.filter { $0.state == "closed" }.compactMap { a in seenOpen[a.folder].map { (a, $0) } }
        seenOpen = seenOpen.filter { openNow.contains($0.key) }
        for f in openNow { seenOpen[f] = now }
        // Not while this app quits accounts itself (an update, Quit All), and one account at a time.
        guard followClaudeUpdates, busy == nil, !followingUpdate, let first = closed.first else { return }
        let (account, seen) = first
        followingUpdate = true
        let args = ["--if-closed-for-update", account.folder, "--since", String(Int(seen.timeIntervalSince1970) - 5)]
        queue.async { [weak self] in
            guard let self = self else { return }
            let check = self.tool.run(["update", "--check"] + args)
            DispatchQueue.main.async {
                guard check.status == 0, self.busy == nil else { self.followingUpdate = false; return }
                self.runLong(L("Updating Claude…"), ["update"] + args) { [weak self] status, output in
                    self?.followingUpdate = false
                    let lines = output.components(separatedBy: "\n").filter { !$0.isEmpty && !$0.hasPrefix("Checking") }
                    self?.notify(status == 0 ? L("Claude is updated") : L("Claude was not updated"), lines.joined(separator: "\n"))
                }
            }
        }
    }

    /// Short names for the menu bar: the first letter, or more letters when two open accounts share one.
    func shortNames(_ accounts: [Account]) -> [String] {
        let names = accounts.map { $0.name == "(default)" ? "Claude" : $0.name }
        var len = 1
        while len < 4 {
            let shorts = names.map { String($0.prefix(len)).uppercased() }
            if Set(shorts).count == shorts.count { break }
            len += 1
        }
        return names.map { n in
            let s = String(n.prefix(len))
            return s.prefix(1).uppercased() + s.dropFirst()
        }
    }

    func drawBar() {
        guard let button = item.button else { return }
        let font = NSFont.monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
        let title = NSMutableAttributedString()
        func put(_ s: String, dim: Bool = false) {
            var attrs: [NSAttributedString.Key: Any] = [.font: font]
            if dim { attrs[.foregroundColor] = NSColor.secondaryLabelColor }
            title.append(NSAttributedString(string: s, attributes: attrs))
        }
        if let b = busy ?? flash {
            put(" " + b)
        } else {
            let open = snap.accounts.filter { $0.isOpen }
            switch barShows {
            case .week, .fiveHour:
                var first = true
                for (a, s) in zip(open, shortNames(open)) {
                    let u = shown(a)
                    guard let v = (barShows == .week ? u.week : u.fiveHour) else { continue }
                    put(first ? " " : " · ")
                    put("\(s) \(v)%", dim: !u.fresh)
                    first = false
                }
            case .open:
                if !open.isEmpty { put(" \(open.count)") }
            case .icon:
                break
            }
            if !snap.update.isEmpty { put(" ↑") }
            if !usageGuard.paused.isEmpty { put(" ⏸") }
            if snap.accounts.contains(where: codeNeedsYou) {
                title.append(NSAttributedString(string: " !", attributes: [
                    .font: NSFont.boldSystemFont(ofSize: NSFont.systemFontSize), .foregroundColor: NSColor.systemRed]))
            }
        }
        button.attributedTitle = title
    }

    // MARK: menu

    func menuWillOpen(_ menu: NSMenu) {
        menuOpen = true
        refresh()
        refreshLive(ifOlderThan: 60)
    }

    func menuDidClose(_ menu: NSMenu) {
        menuOpen = false
        if menuStale { menuStale = false; buildMenu() }
    }

    func add(_ title: String, _ action: Selector?, key: String = "", enabled: Bool = true,
             to m: NSMenu? = nil) -> NSMenuItem {
        let it = NSMenuItem(title: title, action: action, keyEquivalent: key)
        it.target = self
        it.isEnabled = enabled
        (m ?? building ?? menu).addItem(it)
        return it
    }

    /// Whether two menus have the same items in the same places, so that one can take the other's titles in place.
    static func sameShape(_ a: NSMenu, _ b: NSMenu) -> Bool {
        guard a.items.count == b.items.count else { return false }
        for (x, y) in zip(a.items, b.items) {
            if x.isSeparatorItem != y.isSeparatorItem || x.isAlternate != y.isAlternate || x.action != y.action ||
                x.keyEquivalent != y.keyEquivalent || x.keyEquivalentModifierMask != y.keyEquivalentModifierMask ||
                (x.submenu == nil) != (y.submenu == nil) { return false }
            if let sa = x.submenu, let sb = y.submenu, !sameShape(sa, sb) { return false }
        }
        return true
    }

    /// Give each item of an open menu what the same item of a newly built one says.
    static func update(_ a: NSMenu, from b: NSMenu) {
        for (x, y) in zip(a.items, b.items) where !x.isSeparatorItem {
            if x.title != y.title { x.title = y.title }
            if x.attributedTitle != y.attributedTitle { x.attributedTitle = y.attributedTitle }
            x.image = y.image
            x.isEnabled = y.isEnabled
            x.toolTip = y.toolTip
            x.representedObject = y.representedObject
            x.state = y.state
            if let sa = x.submenu, let sb = y.submenu { update(sa, from: sb) }
        }
    }

    /// Builds the menu afresh. While it is open, only titles change, in place: taking every item out and putting new
    /// ones in while the menu is on screen makes macOS lay it out again, so it jumped and grew under the pointer. A
    /// change of shape (an account opened, a session started) waits until the menu closes.
    func buildMenu() {
        let fresh = NSMenu()
        building = fresh
        fill(fresh)
        building = nil
        if menuOpen {
            if Controller.sameShape(menu, fresh) { Controller.update(menu, from: fresh) } else { menuStale = true }
            return
        }
        let items = fresh.items
        fresh.removeAllItems()
        menu.removeAllItems()
        for it in items { menu.addItem(it) }
    }

    /// Put the accounts in this order (their folders): in the menu, the menu bar and Settings; ⌘1–⌘9 follow it.
    func reorder(_ folders: [String]) {
        prefs.set(folders, forKey: AccountOrder.key)
        snap.accounts = AccountOrder.apply(snap.accounts)
        redraw()
    }

    func dot(_ c: NSColor, filled: Bool) -> NSImage {
        let img = NSImage(size: NSSize(width: 12, height: 12), flipped: false) { _ in
            let r = NSRect(x: 2, y: 2, width: 8, height: 8)
            if filled {
                c.setFill(); NSBezierPath(ovalIn: r).fill()
            } else {
                c.setStroke(); let p = NSBezierPath(ovalIn: r.insetBy(dx: 0.6, dy: 0.6)); p.lineWidth = 1.2; p.stroke()
            }
            return true
        }
        return img
    }

    func usageLine(_ a: Account) -> String {
        var parts: [String] = []
        let rel = RelativeDateTimeFormatter()
        rel.unitsStyle = .abbreviated
        let u = shown(a)
        if signedIn[a.folder] == false {
            parts.append(L("not signed in, click to log in"))
        } else if let r = u.live {
            func part(_ name: String, _ l: Limit?) {
                guard let l = l else { return }
                parts.append("\(name) \(l.percent)%" + (l.resets.map { L(" (resets \(rel.localizedString(for: $0, relativeTo: Date())))") } ?? ""))
            }
            part("5-hour", r.fiveHour)
            part("week", r.week)
            if parts.isEmpty { parts.append(r.noLimits ? L("claude.ai reports no usage limits") : L("no limits right now")) }
        } else {
            if let f = u.fiveHour { parts.append(L("5-hour \(f)%")) }
            if let w = u.week { parts.append(L("week \(w)%")) }
            if parts.isEmpty {
                parts.append(L("no usage recorded yet"))
            } else if let d = a.recorded {
                parts.append(L("recorded \(rel.localizedString(for: d, relativeTo: Date()))"))
            }
            if liveOn, let p = live.result(a.folder)?.problem { parts.append("live: \(p)") }
        }
        let n = usageGuard.pausedCount(a.folder)
        if n > 0 { parts.append(n == 1 ? L("1 session paused") : L("\(n) sessions paused")) }
        if let note = codeState[a.folder]?.menuNote { parts.insert(note, at: 0) }
        switch a.state {
        case "open": break
        case "broken": parts.insert(L("launcher broken"), at: 0)
        default: parts.insert(L("closed"), at: 0)
        }
        return parts.joined(separator: " · ")
    }

    func fill(_ menu: NSMenu) {
        func bold(_ it: NSMenuItem) {
            it.attributedTitle = NSAttributedString(string: it.title,
                attributes: [.font: NSFont.boldSystemFont(ofSize: NSFont.systemFontSize)])
        }
        var top = false
        for (i, a) in snap.accounts.enumerated() where usageGuard.pausedCount(a.folder) > 0 {
            let n = usageGuard.pausedCount(a.folder)
            let it = add(L("Resume \(a.title)’s Paused Sessions (\(n))"), #selector(resumeSessions(_:)))
            it.representedObject = i
            it.toolTip = L("They were paused at the hard usage limit set for this account in Settings.")
            bold(it)
            top = true
        }
        for (i, a) in snap.accounts.enumerated() where codeNeedsYou(a) {
            let it: NSMenuItem
            switch codeState[a.folder] {
            case .signInAgain?:
                it = add(L("Sign In Again to \(a.title) for Claude Code…"), #selector(signInAgainFromMenu(_:)))
                it.toolTip = L("claude.ai says this account's sign-in is too old for Claude Code. Its window comes ",
                    "forward; after you sign in, a new Code session opens there.")
            case .approve?:
                it = add(L("Approve Claude in \(a.title)…"), #selector(approveFromMenu(_:)))
                it.toolTip = L("claude.ai wants you to approve Claude in a new Code session. Do it soon: after a day ",
                    "or two you have to sign in again instead.")
            default:
                continue
            }
            it.representedObject = i
            it.isEnabled = busy == nil
            it.attributedTitle = NSAttributedString(string: it.title, attributes: [
                .font: NSFont.boldSystemFont(ofSize: NSFont.systemFontSize), .foregroundColor: NSColor.systemRed])
            top = true
        }
        if updater.staged != nil {
            bold(add(L("Restart to Update to \(updater.stagedVersion)"), #selector(installAppUpdate)))
            top = true
        } else if let r = updater.offered {
            bold(add(L("Claude Multi Desktop Bar \(r.version) Is Available…"), #selector(showAppUpdate)))
            top = true
        }
        if top { menu.addItem(.separator()) }
        if let p = snap.problem, snap.claudePath.isEmpty {
            _ = add(p, nil, enabled: false)
        } else if let b = busy {
            _ = add(b, nil, enabled: false)
        } else if !snap.update.isEmpty {
            let it = add(L("Update Claude to \(snap.update) and reopen accounts…"), #selector(updateClaude), key: "u")
            it.attributedTitle = NSAttributedString(string: it.title,
                attributes: [.font: NSFont.boldSystemFont(ofSize: NSFont.systemFontSize)])
            _ = add(L("Claude \(snap.version) is installed"), nil, enabled: false)
        } else {
            _ = add(L("Check for Claude Updates"), #selector(checkForUpdates), key: "u")
            _ = add(L("Claude \(snap.version) · no update downloaded yet"), nil, enabled: false)
        }
        menu.addItem(.separator())

        if snap.accounts.isEmpty {
            _ = add(L("No accounts yet"), nil, enabled: false)
        }
        for (i, a) in snap.accounts.enumerated() {
            let it = add(a.title, #selector(pickAccount(_:)), key: i < 9 ? "\(i + 1)" : "")
            it.representedObject = i
            it.image = dot(a.color, filled: a.isOpen)
            let title = NSMutableAttributedString(string: a.title,
                attributes: [.font: NSFont.menuFont(ofSize: 0)])
            title.append(NSAttributedString(string: "\n" + usageLine(a), attributes: [
                .font: NSFont.menuFont(ofSize: NSFont.smallSystemFontSize),
                .foregroundColor: codeNeedsYou(a) ? NSColor.systemRed :
                    NSColor.secondaryLabelColor,
            ]))
            it.attributedTitle = title
            it.toolTip = signedIn[a.folder] == false ? L("Open this account's window and log in with your email ",
                "address, then open the emailed link on your phone and type the code it shows") :
                a.isOpen ? L("Bring this account's window to the front") : L("Open this account")
            it.isEnabled = busy == nil
            let edit = add(L("Edit \(a.title)…"), #selector(editAccount(_:)), key: i < 9 ? "\(i + 1)" : "")
            edit.keyEquivalentModifierMask = [.command, .option]
            edit.isAlternate = true
            edit.representedObject = i
            edit.isEnabled = busy == nil
        }
        if !snap.accounts.isEmpty {
            if !liveOn {
                _ = add(L("Usage is what Claude last recorded for each account."), nil, enabled: false)
            } else if let p = live.keyProblem {
                _ = add(L("Live usage: \(p). Choose Refresh to ask again."), nil, enabled: false)
            } else if let t = live.lastRun {
                let f = DateFormatter(); f.timeStyle = .short
                _ = add(L("Live usage from claude.ai, checked at \(f.string(from: t))."), nil, enabled: false)
            }
        }
        menu.addItem(.separator())

        addSessions()
        menu.addItem(.separator())

        let idle = busy == nil
        let closed = snap.accounts.filter { $0.state == "closed" }
        _ = add(L("Add Account…"), #selector(addAccount), key: "n", enabled: idle && !snap.claudePath.isEmpty)
        _ = add(L("Open All Accounts"), #selector(openAll), enabled: idle && !closed.isEmpty)
        let quitItem = add(L("Quit"), nil, enabled: idle && snap.accounts.contains { $0.isOpen })
        let sub = NSMenu()
        for (i, a) in snap.accounts.enumerated() where a.isOpen {
            let it = add(a.title, #selector(quitAccount(_:)), to: sub)
            it.representedObject = i
        }
        sub.addItem(.separator())
        _ = add(L("Quit All Accounts"), #selector(quitAll), to: sub)
        quitItem.submenu = sub
        menu.addItem(.separator())

        _ = add(L("Settings…"), #selector(openSettingsFromMenu), key: ",")
        _ = add(L("Refresh"), #selector(refreshNow), key: "r")
        menu.addItem(.separator())
        _ = add(L("Quit Claude Multi Desktop Bar"), #selector(quitBar), key: "q")
    }

    /// Claude Code Sessions ▸ the running sessions, grouped by account. Click copies a session's name, which is how a
    /// session in another account addresses it; ⌥-click copies a request to take over its work.
    func addSessions() {
        let peers = snap.peers
        let top = add(peers.isEmpty ? L("Claude Code Sessions") : L("Claude Code Sessions (\(peers.count))"), nil)
        let sub = NSMenu()
        sub.autoenablesItems = false
        top.submenu = sub
        if peers.isEmpty {
            _ = add(L("No Claude Code sessions are running"), nil, enabled: false, to: sub)
            return
        }
        var counts: [String: Int] = [:]
        for p in peers { counts[p.circle + "\t" + p.name, default: 0] += 1 }
        // Accounts in the order the menu lists them, then sessions no listed account claims.
        var groups: [(String, [Peer])] = []
        var taken = Set<Int>()
        for a in snap.accounts {
            let idx = peers.indices.filter { !taken.contains($0) && !peers[$0].folder.isEmpty && peers[$0].folder == a.folder }
            if idx.isEmpty { continue }
            idx.forEach { taken.insert($0) }
            groups.append((a.title, idx.map { peers[$0] }))
        }
        let rest = peers.indices.filter { !taken.contains($0) }.map { peers[$0] }
        for label in Array(Set(rest.map { $0.account })).sorted() {
            let title = label == "terminal" ? L("Started in a terminal") : label == "?" ? L("Account not known yet") :
                label == "default" ? "Claude" : "Claude \(label)"
            groups.append((title, rest.filter { $0.account == label }))
        }
        let small: [NSAttributedString.Key: Any] = [
            .font: NSFont.menuFont(ofSize: NSFont.smallSystemFontSize), .foregroundColor: NSColor.secondaryLabelColor]
        for (gi, (title, list)) in groups.enumerated() {
            if gi > 0 { sub.addItem(.separator()) }
            let separate = list.allSatisfy { $0.separate }
            _ = add(title + (separate ? L(" · separate") : ""), nil, enabled: false, to: sub)
            for p in list {
                let it = add(p.name, #selector(copySessionName(_:)), to: sub)
                it.representedObject = p.name
                it.indentationLevel = 1
                let t = NSMutableAttributedString(string: p.name, attributes: [.font: NSFont.menuFont(ofSize: 0)])
                var note = "  " + (p.status == "busy" ? L("busy") : p.status == "idle" ? L("idle") : p.status)
                let same = counts[p.circle + "\t" + p.name] ?? 0
                if same > 1 { note += L(" · \(same) sessions share this name, rename one") }
                t.append(NSAttributedString(string: note, attributes: small))
                it.attributedTitle = t
                it.toolTip = (p.separate ?
                    L("Copies \u{201C}\(p.name)\u{201D}. Paste it into another session of this account (a separate ",
                      "account's sessions reach only each other), for example:") :
                    L("Copies \u{201C}\(p.name)\u{201D}. Paste it into a session in another account, for example:")) +
                    " " + L("Send \(p.name) the plan, or Take over from \(p.name).")
                let alt = add(L("Copy \u{201C}Take over from \(p.name)\u{2026}\u{201D}"), #selector(copyTakeOver(_:)), to: sub)
                alt.representedObject = p.takeOver
                alt.indentationLevel = 1
                alt.isAlternate = true
                alt.keyEquivalentModifierMask = [.option]
            }
        }
        sub.addItem(.separator())
        _ = add(L("Click copies a session\u{2019}s name."), nil, enabled: false, to: sub)
        _ = add(L("\u{2325}-click copies a take-over request."), nil, enabled: false, to: sub)
        _ = add(L("Paste it into a session in another account."), nil, enabled: false, to: sub)
    }

    @objc func copySessionName(_ sender: NSMenuItem) {
        guard let name = sender.representedObject as? String else { return }
        copy(name, shown: L("Copied \u{201C}\(name)\u{201D}"))
    }

    @objc func copyTakeOver(_ sender: NSMenuItem) {
        guard let text = sender.representedObject as? String else { return }
        copy(text, shown: L("Copied the take-over request"))
    }

    func copy(_ text: String, shown: String) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(text, forType: .string)
        showFlash(shown)
    }

    // MARK: actions

    @objc func refreshNow() {
        live.retryKeychain()
        refresh()
        refreshLive()
    }

    @objc func openSettingsFromMenu() { openSettings() }

    @objc func resumeSessions(_ sender: NSMenuItem) {
        guard let a = account(sender) else { return }
        usageGuard.resumeByUser(a)
    }

    @objc func showAppUpdate() { updater.showWindow() }

    @objc func installAppUpdate() {
        do { try updater.install(relaunch: true) } catch {
            alert(L("The update was not installed"), error.localizedDescription)
        }
    }

    /// What a bug report needs, without names, e-mail addresses or anything from the accounts' sign-ins.
    func diagnostics() -> String {
        let os = ProcessInfo.processInfo.operatingSystemVersion
        var arch = "x86_64"
        #if arch(arm64)
        arch = "arm64"
        #endif
        let accounts = snap.accounts
        let home = NSHomeDirectory()
        var lines = [
            "Claude Multi Desktop Bar \(updater.current) at \(Bundle.main.bundlePath.replacingOccurrences(of: home, with: "~"))",
            tool.run(["version"]).output.trimmingCharacters(in: .whitespacesAndNewlines),
            "macOS \(os.majorVersion).\(os.minorVersion).\(os.patchVersion) (\(arch))",
            snap.claudePath.isEmpty ? "Claude.app not found" :
                "Claude \(snap.version) at \(snap.claudePath.replacingOccurrences(of: home, with: "~"))" +
                (snap.update.isEmpty ? "" : ", update \(snap.update) downloaded"),
            "Accounts: \(accounts.count) (\(accounts.filter { $0.isOpen }.count) open, " +
                "\(accounts.filter { $0.ours }.count) with a launcher made here, " +
                "\(accounts.filter { !$0.ours && !$0.launcher.isEmpty }.count) with a hand-made launcher, " +
                "\(accounts.filter { $0.launcher.isEmpty }.count) without one, " +
                "\(accounts.filter { $0.state == "broken" }.count) broken, " +
                "\(accounts.filter { signedIn[$0.folder] == false }.count) not signed in)",
            "Claude Code sessions: \(snap.peers.count)",
            "Claude Code sign-in: \(accounts.filter { codeState[$0.folder]?.kind == "signin" }.count) to sign in " +
                "again, \(accounts.filter { codeState[$0.folder]?.kind == "approve" }.count) to approve" +
                (watchCodeSignIn ? "" : " (not watched)"),
            "Live usage: " + (liveOn ? "on" + (live.keyProblem.map { " (\($0))" } ?? "") : "off"),
            "Usage limits set: \(accounts.filter { usageGuard.limits($0.folder) != AccountLimits() }.count) account(s); " +
                "paused sessions: \(usageGuard.paused.values.map { $0.count }.reduce(0, +))",
            "Open at login: \(LoginItem.isOn ? "on" : "off"); shortcut: \(Shortcut.load()?.display ?? "none"); " +
                "update checks: \(updater.autoCheck ? "on" : "off")" + (updater.autoInstall ? ", installed by themselves" : ""),
        ]
        if let e = updater.lastError { lines.append("Last update check failed: \(e)") }
        if let p = snap.problem { lines.append("Problem: \(p)") }
        return lines.joined(separator: "\n")
    }

    @objc func editAccount(_ sender: NSMenuItem) {
        guard let a = account(sender) else { return }
        openSettings(select: a.folder)
    }

    func openSettings(select folder: String? = nil) {
        if settings == nil { settings = SettingsWindow(bar: self) }
        settings?.show(select: folder)
    }

    /// Text shown in the menu bar for a few seconds; unlike busy, it blocks nothing.
    func showFlash(_ text: String, seconds: Double = 3) {
        flash = text
        drawBar()
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { [weak self] in
            guard let self = self, self.flash == text else { return }
            self.flash = nil
            self.drawBar()
        }
    }

    @objc func toggleLive() {
        liveOn = !liveOn
        if liveOn { live.retryKeychain(); refreshLive() }
        drawBar(); buildMenu()
    }

    @objc func pickBarShows(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String, let m = BarShows(rawValue: raw) { barShows = m }
        buildMenu()
    }

    @objc func toggleLogin() { LoginItem.set(!LoginItem.isOn); buildMenu() }

    @objc func quitBar() { NSApp.terminate(nil) }

    func account(_ sender: NSMenuItem) -> Account? {
        guard let i = sender.representedObject as? Int, i < snap.accounts.count else { return nil }
        return snap.accounts[i]
    }

    /// Open an account, or bring its window to the front when it is already open.
    @objc func pickAccount(_ sender: NSMenuItem) {
        guard let a = account(sender) else { return }
        openOrFront(a)
    }

    /// Bring an open account's window forward, or open it.
    func openOrFront(_ a: Account) {
        if signedIn[a.folder] == false { showFlash(L("Log in with your email; open its link on your phone for the code"), seconds: 6) }
        if a.state == "broken" {
            alert(L("\(a.title) cannot open"), L("Its launcher opens a Claude.app that is no longer there. ",
                  "Repair it in Terminal with: claude-multi-desktop doctor --fix"))
            return
        }
        if a.isOpen {
            for pid in a.pids {
                if let app = NSRunningApplication(processIdentifier: pid), app.activate(options: [.activateAllWindows]) {
                    return
                }
            }
        }
        open(a)
    }

    func open(_ a: Account) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        if !a.launcher.isEmpty {
            p.arguments = [a.launcher]
        } else {
            // No launcher: open Claude.app with the account's folder, as a launcher would (a new instance, so another
            // account's window is not just brought forward).
            p.arguments = ["-n", "-a", snap.claudePath] +
                (a.codeHome.isEmpty ? [] : ["--env", "CLAUDE_CONFIG_DIR=\(a.codeHome)"]) +
                ["--args", "--user-data-dir=\(a.folder)"]
        }
        try? p.run()
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in self?.refresh() }
    }

    @objc func openAll() {
        let closed = snap.accounts.filter { $0.state == "closed" }
        for (n, a) in closed.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(n) * 1.5) { [weak self] in self?.open(a) }
        }
    }

    /// Make a launcher for a new account and open its window, where the user logs in. Claude hands the browser
    /// sign-in back through a claude:// link, which macOS gives to one of the open Claude windows; so the other
    /// accounts can be closed while the user signs in, and they open again once the new account is signed in.
    @objc func addAccount() {
        let others = snap.accounts.filter { $0.isOpen }
        let a = NSAlert()
        a.messageText = L("Add a Claude account")
        a.informativeText = L("Name it after the account, such as Work or Client. A launcher “Claude NAME” is made in ",
            "~/Applications and a new Claude window opens for it. Your other accounts stay signed in.")
        let form = AddAccountForm(othersOpen: !others.isEmpty)
        let (stack, field, icon, closeOthers) = (form.view, form.field, form.icon, form.closeOthers)
        a.accessoryView = stack
        a.addButton(withTitle: L("Add and Open"))
        a.addButton(withTitle: L("Cancel"))
        a.window.initialFirstResponder = field
        NSApp.activate(ignoringOtherApps: true)
        guard a.runModal() == .alertFirstButtonReturn else { return }
        let name = field.stringValue.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        let style = icon.indexOfSelectedItem == 1 ? "claude" : "letter"
        let reopen = closeOthers.state == .on ? others : []

        busy = L("Adding \(name)…")
        drawBar(); buildMenu()
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }
            var failure: String?
            var folder = ""
            if !reopen.isEmpty {
                let q = self.tool.run(["quit", "--all"])
                if q.status != 0 { failure = q.output }
            }
            if failure == nil {
                let r = self.tool.run(["add", name, "--icon", style])
                if r.status != 0 { failure = r.output }
                for line in r.output.components(separatedBy: "\n") where line.hasPrefix("Account  ") {
                    folder = String(line.dropFirst("Account  ".count))
                }
            }
            if failure == nil {
                let o = self.tool.run(["open", name])
                if o.status != 0 { failure = o.output }
            }
            DispatchQueue.main.async {
                self.busy = nil
                self.drawBar()
                if let f = failure {
                    let lines = f.components(separatedBy: "\n").filter { !$0.isEmpty }.suffix(4)
                    self.alert(L("Claude \(name) was not added"), lines.joined(separator: "\n"))
                    self.reopenClosed(reopen)
                } else {
                    self.notify(L("Log in with your email"), L("In the Claude \(name) window, log in with your email ",
                                "address, then open the emailed link on your phone and type the code it shows."))
                    self.settings?.accounts.selected = folder.isEmpty ? nil : folder
                    self.watchSignIn(title: "Claude \(name)", folder: folder, reopen: reopen)
                }
                self.refresh()
            }
        }
    }

    /// Wait (up to 15 minutes) until the new account has a sign-in, then say so and reopen the accounts closed for it.
    func watchSignIn(title: String, folder: String, reopen: [Account]) {
        signInWatch?.invalidate()
        let started = Date()
        signInWatch = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] t in
            guard let self = self else { t.invalidate(); return }
            let done = !folder.isEmpty && LiveUsage.isSignedIn(folder: folder)
            let gaveUp = Date().timeIntervalSince(started) > 15 * 60
            guard done || gaveUp else { return }
            t.invalidate()
            self.signInWatch = nil
            if done { self.notify(L("\(title) is logged in"), L("Its usage shows here from now on.")) }
            self.reopenClosed(reopen)
            self.refresh()
            self.refreshLive()
        }
    }

    /// Open again those of these accounts that are closed now.
    func reopenClosed(_ accounts: [Account]) {
        guard !accounts.isEmpty else { return }
        queue.async { [weak self] in
            guard let self = self else { return }
            let now = parseStatus(self.tool.run(["status", "--tsv"]).output)
            let closedNow = Set(now.accounts.filter { $0.state == "closed" }.map { $0.folder })
            DispatchQueue.main.async {
                for (n, a) in accounts.filter({ closedNow.contains($0.folder) }).enumerated() {
                    DispatchQueue.main.asyncAfter(deadline: .now() + Double(n) * 1.5) { [weak self] in self?.open(a) }
                }
            }
        }
    }

    @objc func quitAccount(_ sender: NSMenuItem) {
        guard let a = account(sender) else { return }
        quit(a)
    }

    func quit(_ a: Account) {
        for pid in a.pids { kill(pid, SIGTERM) }   // as Cmd-Q does: Claude saves its state and closes
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in self?.refresh() }
    }

    @objc func quitAll() {
        runLong(L("Quitting…"), ["quit", "--all"]) { [weak self] status, output in
            if status != 0 { self?.alert(L("Some accounts did not quit"), output) }
        }
    }

    /// Ask a running Claude to check for updates, by pressing Claude's own Check for Updates menu item (this needs
    /// Accessibility access). Claude then downloads the update by itself, and the menu bar shows an arrow once it has.
    @objc func checkForUpdates() {
        guard let pid = snap.accounts.first(where: { $0.isOpen })?.pids.first else {
            alert(L("No Claude window is open"), L("Claude checks for updates while it runs. Open any account, then choose ",
                  "Check for Claude Updates again."))
            return
        }
        let trusted = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        guard trusted else {
            alert(L("Allow Accessibility first"),
                  L("To press Claude's own Check for Updates for you, this app needs Accessibility access: System ",
                  "Settings → Privacy & Security → Accessibility → turn on Claude Multi Desktop Bar. Then choose ",
                  "Check for Claude Updates again."))
            return
        }
        let english = "Check for Updates"
        guard pressMenuItem(pid: pid, titles: [english]) ||
              pressMenuItem(pid: pid, titles: claudeMenuTitles(app: snap.claudePath, english: english)) else {
            alert(L("Could not reach Claude's menu"), L("Choose Claude → Check for Updates in any Claude window instead."))
            return
        }
        notify(L("Claude is checking…"), L("When Claude has downloaded an update, an arrow appears here; choose it to install."))
        for delay in [10.0, 30, 60, 120, 240] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in self?.refresh() }
        }
    }

    @objc func updateClaude() {
        let open = snap.accounts.filter { $0.isOpen }.map { $0.title }
        let a = NSAlert()
        a.messageText = L("Update Claude to \(snap.update)?")
        a.informativeText = (open.isEmpty ? L("No Claude window is open.") :
            L("Claude quits in every account first (\(open.joined(separator: ", "))), the way ⌘Q does, ",
            "and those accounts open again after the update.")) +
            L("\n\nIf a window asks about unsaved work, answer it; nothing is installed until every window has closed.")
        a.addButton(withTitle: L("Update"))
        a.addButton(withTitle: L("Cancel"))
        NSApp.activate(ignoringOtherApps: true)
        guard a.runModal() == .alertFirstButtonReturn else { return }
        runLong(L("Updating Claude…"), ["update", "--yes"]) { [weak self] status, output in
            let lines = output.components(separatedBy: "\n").filter { !$0.isEmpty && !$0.hasPrefix("Checking") }
            if status == 0 {
                self?.notify(L("Claude is updated"), lines.joined(separator: "\n"))
            } else {
                self?.alert(L("Claude was not updated"), lines.joined(separator: "\n"))
            }
        }
    }

    func runLong(_ label: String, _ args: [String], done: @escaping (Int32, String) -> Void) {
        busy = label
        drawBar(); buildMenu()
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }
            let r = self.tool.run(args)
            DispatchQueue.main.async {
                self.busy = nil
                self.drawBar()
                done(r.status, r.output)
                self.refresh()
            }
        }
    }

    func alert(_ title: String, _ text: String) {
        let a = NSAlert()
        a.messageText = title
        a.informativeText = text
        NSApp.activate(ignoringOtherApps: true)
        a.runModal()
    }

    /// A short message that goes away by itself: shown in the menu bar for a few seconds.
    func notify(_ title: String, _ text: String) {
        busy = title
        drawBar()
        item.button?.toolTip = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 6) { [weak self] in
            guard let self = self else { return }
            if self.busy == title { self.busy = nil }
            self.item.button?.toolTip = L("Claude accounts")
            self.drawBar(); self.buildMenu()
        }
    }
}

/// Loads what the script reports, as refresh() does but at once: for the --print- and --render- options.
func loadNow(_ c: Controller) {
    c.snap = parseStatus(c.tool.run(["status", "--tsv"]).output)
    c.snap.accounts = AccountOrder.apply(c.snap.accounts)
    c.snap.peers = parsePeers(c.tool.run(["peers", "--tsv"]).output)
    for a in c.snap.accounts { c.signedIn[a.folder] = LiveUsage.isSignedIn(folder: a.folder) }
    c.codeWatch.update()
    for a in c.snap.accounts { c.codeState[a.folder] = c.codeWatch.state(folder: a.folder) }
}

/// Prints what the menu bar item and its menu show right now, then exits: for tests, and for a look without a screen.
func printMenu(_ c: Controller) {
    loadNow(c)
    c.drawBar()
    c.buildMenu()
    let bar = c.item.button?.attributedTitle ?? NSAttributedString()
    var shown = ""
    bar.enumerateAttributes(in: NSRange(location: 0, length: bar.length)) { attrs, range, _ in
        let s = (bar.string as NSString).substring(with: range)
        let color = attrs[.foregroundColor] as? NSColor
        shown += color == nil ? s : color == NSColor.systemRed ? "{red:\(s)}" : "{dim:\(s)}"
    }
    print("bar: [\(shown)]")
    func dump(_ m: NSMenu, _ indent: String) {
        for it in m.items {
            if it.isSeparatorItem { print(indent + "----"); continue }
            let title = (it.attributedTitle?.string ?? it.title).replacingOccurrences(of: "\n", with: "\n" + indent + "    ")
            let mark = (it.state == .on ? "✓ " : "") + (it.isAlternate ? "⌥ " : "")
            let key = it.keyEquivalent.isEmpty ? "" : "  ⌘" + it.keyEquivalent.uppercased()
            print(indent + mark + title + (it.isEnabled ? "" : "  (disabled)") + key)
            if let sub = it.submenu { dump(sub, indent + "    ") }
        }
    }
    dump(c.menu, "")
}

/// Prints each account's live usage from claude.ai, then exits. Prints percentages and problems, never the sign-in.
func printUsage(_ c: Controller) {
    c.snap = parseStatus(c.tool.run(["status", "--tsv"]).output)
    c.live.refresh(folders: c.snap.accounts.map { $0.folder }, appVersion: c.snap.version)
    for a in c.snap.accounts {
        guard let r = c.live.result(a.folder) else { continue }
        if let p = r.problem { print("\(a.title): \(p)"); continue }
        if r.noLimits { print("\(a.title): claude.ai reports no usage limits"); continue }
        print("\(a.title): " + r.limits.map { "\($0.key) \($0.percent)%" }.joined(separator: ", "))
    }
}

/// Press the menu item of app PID whose title starts with the given text, searching its menu bar a few levels deep.
/// Claude's own name for a menu item in every language Claude comes in. Claude's menus follow the language Claude
/// runs in, so the English title alone finds nothing on a Mac set to another language. The names are read from the
/// installed Claude's app.asar: its index says where each language's file starts, and nothing is unpacked.
func claudeMenuTitles(app: String, english: String) -> [String] {
    var titles = [english]
    guard let file = FileHandle(forReadingAtPath: app + "/Contents/Resources/app.asar") else { return titles }
    defer { try? file.close() }
    let head = [UInt8](file.readData(ofLength: 16))
    guard head.count == 16 else { return titles }
    func number(_ at: Int) -> Int { (0..<4).reduce(0) { $0 | Int(head[at + $1]) << (8 * $1) } }
    let start = UInt64(8 + number(4)), length = number(12)
    guard length > 0, length < 64 << 20,
          let index = (try? JSONSerialization.jsonObject(with: file.readData(ofLength: length))) as? [String: Any]
    else { return titles }
    var folder: [String: Any]? = index
    for name in ["resources", "i18n"] { folder = (folder?["files"] as? [String: Any])?[name] as? [String: Any] }
    guard let files = folder?["files"] as? [String: Any] else { return titles }
    func table(_ name: String) -> [String: Any]? {
        guard let entry = files[name] as? [String: Any], let size = entry["size"] as? Int, size > 0, size < 16 << 20,
              let offset = (entry["offset"] as? String).flatMap({ UInt64($0) }) else { return nil }
        file.seek(toFileOffset: start + offset)
        return (try? JSONSerialization.jsonObject(with: file.readData(ofLength: size))) as? [String: Any]
    }
    let keys = (table("en-US.json") ?? [:]).filter { ($0.value as? String)?.hasPrefix(english) == true }.map { $0.key }
    guard !keys.isEmpty else { return titles }
    for name in files.keys.sorted() where name.hasSuffix(".json") && name != "en-US.json" {
        guard let other = table(name) else { continue }
        for key in keys {
            guard var title = other[key] as? String else { continue }
            while let last = title.last, "….  ".contains(last) { title.removeLast() }
            if !title.isEmpty, !titles.contains(title) { titles.append(title) }
        }
    }
    return titles
}

func pressMenuItem(pid: pid_t, titles: [String]) -> Bool {
    func attr(_ e: AXUIElement, _ name: String) -> CFTypeRef? {
        var v: CFTypeRef?
        return AXUIElementCopyAttributeValue(e, name as CFString, &v) == .success ? v : nil
    }
    func find(_ e: AXUIElement, depth: Int) -> AXUIElement? {
        if let t = attr(e, kAXTitleAttribute) as? String, titles.contains(where: t.hasPrefix) { return e }
        guard depth < 4, let kids = attr(e, kAXChildrenAttribute) as? [AXUIElement] else { return nil }
        for k in kids { if let f = find(k, depth: depth + 1) { return f } }
        return nil
    }
    guard let bar = attr(AXUIElementCreateApplication(pid), kAXMenuBarAttribute) else { return false }
    // swiftlint:disable:next force_cast
    guard let item = find(bar as! AXUIElement, depth: 0) else { return false }
    return AXUIElementPerformAction(item, kAXPressAction as CFString) == .success
}

let app = NSApplication.shared
let args = CommandLine.arguments
let testRun = args.contains { ["--print-", "--render-", "--check-", "--install-"].contains(where: $0.hasPrefix) }
if !testRun { Controller.placeAtRightEnd() }
let controller = Controller()
if args.contains("--print-settings") {
    loadNow(controller)
    printSettings(controller)
    exit(0)
}
if let i = args.firstIndex(of: "--render-settings"), i + 1 < args.count {
    loadNow(controller)
    renderSettings(controller, into: args[i + 1])
    exit(0)
}
if args.contains("--print-usage") {
    printUsage(controller)
    exit(0)
}
if args.contains("--print-menu") {
    printMenu(controller)
    exit(0)
}
if args.contains("--print-claude-menu-titles") {
    loadNow(controller)
    print(claudeMenuTitles(app: controller.snap.claudePath, english: "Check for Updates").joined(separator: "\n"))
    exit(0)
}
if args.contains("--check-code-signin") {
    // What the user is told about Claude Code's sign-ins, as after a refresh that found these states; told once each.
    loadNow(controller)
    for a in controller.snap.accounts {
        let st = controller.codeWatch.status(folder: a.folder)
        print("state: \(a.title) \(st.state.kind)" + (st.confirmed ? " confirmed" : ""))
    }
    let confirmed = Set(controller.snap.accounts.filter { controller.codeWatch.status(folder: $0.folder).confirmed }
        .map { $0.folder })
    var before: [String: CodeSignIn] = [:]
    for a in controller.snap.accounts {
        before[a.folder] = ProcessInfo.processInfo.environment["CMD_BAR_CODE_BEFORE"] == "signin" ?
            .signInAgain(since: Date(timeIntervalSince1970: 0)) : .fine
    }
    controller.noticeCodeSignIn(old: before, new: controller.codeState, confirmed: confirmed)
    exit(0)
}
if args.contains("--check-open-menu") {
    // Rebuild the menu as if it were open: its items must stay the same objects, only their titles may change, and a
    // change of shape must wait until the menu closes.
    loadNow(controller)
    controller.buildMenu()
    let before = controller.menu.items.map { ObjectIdentifier($0) }
    controller.menuOpen = true
    if let i = controller.snap.accounts.firstIndex(where: { controller.signedIn[$0.folder] != false }) {
        let a = controller.snap.accounts[i]
        controller.snap.accounts[i] = Account(name: a.name, state: a.state, launcher: a.launcher, folder: a.folder,
                                              pids: a.pids, colorHex: a.colorHex, fiveHour: 12, week: 34,
                                              recorded: Date())
    }
    controller.buildMenu()
    let same = controller.menu.items.map { ObjectIdentifier($0) } == before
    let titles = controller.menu.items.map { $0.attributedTitle?.string ?? $0.title }
    print("open, same shape: " + (same ? "same items" : "items replaced") +
          (titles.contains { $0.contains("week 34%") } ? ", new usage shown" : ", old usage shown"))
    controller.snap.accounts.removeLast()
    controller.buildMenu()
    print("open, new shape: " + (controller.menu.items.map { ObjectIdentifier($0) } == before ? "same items" :
          "items replaced") + (controller.menuStale ? ", rebuilt when closed" : ""))
    controller.menuDidClose(controller.menu)
    print("closed: " + (controller.menu.items.count == before.count ? "same count" : "rebuilt"))
    exit(0)
}
/// Waits on the main run loop, which delivers the answers of the updater, until done says so.
func wait(until done: () -> Bool) {
    while !done() { RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.05)) }
}
if args.contains("--check-limits") {
    // Compare usage with the limits set, print what would be shown, the menu, and which sessions were paused; then
    // resume them and say whether they run again.
    loadNow(controller)
    controller.usageGuard.printOnly = true
    controller.usageGuard.check()
    let pids = controller.usageGuard.paused.values.flatMap { $0.keys }
    for (folder, ps) in controller.usageGuard.paused {
        for (pid, name) in ps {
            print("paused: \(name) in \((folder as NSString).lastPathComponent), " +
                  (UsageGuard.isStopped(pid) ? "stopped" : "running"))
        }
    }
    printMenu(controller)
    controller.usageGuard.resumeAll()
    for pid in pids { print("after resume: " + (UsageGuard.isStopped(pid) ? "stopped" : "running")) }
    exit(0)
}
if args.contains("--check-update") || args.contains("--install-update") {
    let u = controller.updater
    var answer: Result<Release?, Error>?
    u.fetch { answer = $0 }
    wait { answer != nil }
    guard case .success(let found) = answer!, let r = found else {
        if case .failure(let e) = answer! { print("check failed: \(e.localizedDescription)") } else { print("no release") }
        exit(1)
    }
    let newer = versionIsNewer(r.version, than: u.current)
    print("current \(u.current), latest \(r.version), " + (newer ? "newer" : "not newer"))
    print("disk image: \(r.dmg?.lastPathComponent ?? "none"), checksum " + (r.digest == nil ? "not listed" : "listed"))
    print("notes: " + r.notes.replacingOccurrences(of: "\n", with: " | "))
    if args.contains("--install-update") {
        guard newer else { exit(1) }
        var staged: Result<URL, Error>?
        u.prepare(r, progress: { _ in }) { staged = $0 }
        wait { staged != nil }
        do {
            _ = try staged!.get()
            try u.install(relaunch: false)
            print("installed \(r.version)")
        } catch {
            print("not installed: \(error.localizedDescription)")
            exit(1)
        }
    }
    exit(0)
}
app.delegate = controller
app.setActivationPolicy(.accessory)
app.run()
