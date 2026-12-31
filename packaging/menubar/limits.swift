// Usage limits per account, off until the user turns them on in Settings → Accounts. A warning shows a window when an
// account reaches a chosen share of its 5-hour or weekly limit. A hard limit also pauses the account's Claude Code
// sessions (SIGSTOP), so they send no more requests, until the user resumes them or, when asked for, until the limit
// resets. Paused sessions are resumed when this app quits, so nothing stays stopped without a way to resume it.
// Unofficial; not affiliated with Anthropic. https://github.com/jackson-cmd/claude-multi-desktop  ·  MIT License
import AppKit

/// Where the app keeps its settings. Tests point it at a throwaway domain with CMD_BAR_PREFS.
let prefs: UserDefaults = ProcessInfo.processInfo.environment["CMD_BAR_PREFS"].flatMap { UserDefaults(suiteName: $0) }
    ?? .standard

struct AccountLimits: Equatable {
    var warnAt = 0              // percent of the 5-hour or weekly limit; 0 is off
    var pauseAt = 0             // percent; 0 is off
    var resumeOnReset = false   // resume paused sessions by themselves once usage is below pauseAt again

    static let warnChoices = [50, 60, 70, 75, 80, 85, 90, 95]
    static let pauseChoices = [75, 80, 85, 90, 95, 98, 100]
    static let defaultWarn = 80
    static let defaultPause = 95
}

/// Runs a closure when a button of a window that does not block the app is pressed.
final class ButtonAction: NSObject {
    let run: () -> Void
    init(_ run: @escaping () -> Void) { self.run = run }
    @objc func fire(_ sender: Any?) { run() }
}

final class UsageGuard {
    unowned let bar: Controller
    /// Claude Code sessions this app paused, by account folder: process id → session name.
    private(set) var paused: [String: [pid_t: String]] = [:]
    /// Accounts the user resumed while still over the hard limit: left running until usage drops below it.
    private var overridden = Set<String>()
    private var shown: [(key: String, alert: NSAlert, actions: [ButtonAction])] = []
    /// Print alerts instead of showing them: for tests.
    var printOnly = false

    init(bar: Controller) {
        self.bar = bar
        // Sessions paused when this app last stopped without quitting (a crash) are still stopped: list them again so
        // that they can be resumed from the menu.
        if let saved = prefs.dictionary(forKey: "pausedSessions") as? [String: [String: String]] {
            for (folder, sessions) in saved {
                for (key, name) in sessions {
                    if let pid = pid_t(key), kill(pid, 0) == 0 { paused[folder, default: [:]][pid] = name }
                }
            }
        }
        overridden = Set(prefs.stringArray(forKey: "limitOverridden") ?? [])
    }

    // MARK: settings

    func limits(_ folder: String) -> AccountLimits {
        guard let v = prefs.dictionary(forKey: "usageLimits")?[folder] as? [String: Any] else { return AccountLimits() }
        return AccountLimits(warnAt: v["warn"] as? Int ?? 0, pauseAt: v["pause"] as? Int ?? 0,
                             resumeOnReset: v["resume"] as? Bool ?? false)
    }

    func set(_ l: AccountLimits, for folder: String) {
        let old = limits(folder)
        var all = prefs.dictionary(forKey: "usageLimits") ?? [:]
        all[folder] = l == AccountLimits() ? nil : ["warn": l.warnAt, "pause": l.pauseAt, "resume": l.resumeOnReset]
        prefs.set(all, forKey: "usageLimits")
        if l.pauseAt == 0 {
            resume(folder)                      // no hard limit any more: nothing of this account stays paused
            overridden.remove(folder)
            save()
        }
        if l.warnAt != old.warnAt || l.pauseAt != old.pauseAt {
            // Forget which thresholds were passed, so that a new one usage is already over is told at once.
            var levels = prefs.dictionary(forKey: "usageLevels") as? [String: Int] ?? [:]
            for k in levels.keys where k.hasPrefix(folder + "|") { levels[k] = nil }
            prefs.set(levels, forKey: "usageLevels")
        }
        check()
    }

    var anyLimits: Bool { !(prefs.dictionary(forKey: "usageLimits") ?? [:]).isEmpty }

    /// True when an account with a limit is within ten points of it, so that live usage is asked for every minute.
    var nearALimit: Bool {
        bar.snap.accounts.contains { a in
            let l = limits(a.folder)
            let lowest = [l.warnAt, l.pauseAt].filter { $0 > 0 }.min()
            guard let t = lowest else { return false }
            let u = bar.shown(a)
            return [u.fiveHour, u.week].contains { ($0 ?? 0) >= t - 10 }
        }
    }

    func pausedCount(_ folder: String) -> Int { paused[folder]?.count ?? 0 }

    // MARK: checking

    /// Compares every account's usage with its limits. Called whenever usage or the list of sessions is read again,
    /// before the menu is drawn.
    func check() {
        var levels = prefs.dictionary(forKey: "usageLevels") as? [String: Int] ?? [:]
        for a in bar.snap.accounts {
            let l = limits(a.folder)
            guard l.warnAt > 0 || l.pauseAt > 0 else { continue }
            let u = bar.shown(a)
            guard u.fresh else { continue }   // figures hours old say nothing about now
            let windows: [(key: String, name: String, percent: Int?, resets: Date?)] = [
                ("five_hour", "5-hour", u.fiveHour, u.live?.fiveHour?.resets),
                ("seven_day", "weekly", u.week, u.live?.week?.resets),
            ]
            var over: (name: String, percent: Int, resets: Date?)?
            var newlyOver = false
            var warn: (name: String, percent: Int, resets: Date?)?
            for w in windows {
                guard let p = w.percent else { continue }
                let key = a.folder + "|" + w.key
                let level = l.pauseAt > 0 && p >= l.pauseAt ? 2 : l.warnAt > 0 && p >= l.warnAt ? 1 : 0
                let before = levels[key] ?? 0
                levels[key] = level
                if level == 2 {
                    if over == nil || p > over!.percent { over = (w.name, p, w.resets) }
                    if before < 2 { newlyOver = true }
                } else if level == 1 && before < 1 && warn == nil {
                    warn = (w.name, p, w.resets)
                }
            }
            if let o = over {
                let n = overridden.contains(a.folder) ? 0 : pauseSessions(of: a)
                if newlyOver { hardLimitReached(a, o, limit: l.pauseAt, newlyPaused: n) }
            } else {
                if overridden.remove(a.folder) != nil { save() }
                if l.resumeOnReset, pausedCount(a.folder) > 0 {
                    let n = resume(a.folder)
                    tell("resumed-\(a.folder)", L("\(a.title)'s sessions are running again"),
                         L("Its usage is below \(l.pauseAt)% again, so the \(sessions(n)) paused at the hard limit ",
                         "carry on."), [(L("OK"), {})])
                }
                if let w = warn { warned(a, w, limit: l.warnAt) }
            }
        }
        prefs.set(levels, forKey: "usageLevels")
    }

    /// Pause the account's Claude Code sessions that are not paused yet; returns how many were paused now.
    @discardableResult
    func pauseSessions(of a: Account) -> Int {
        var n = 0
        for p in bar.snap.peers where p.folder == a.folder && p.pid > 0 && paused[a.folder]?[p.pid] == nil {
            // Only a Claude Code process: never this app, Claude itself, or a process that took over a gone session's id.
            guard p.pid != getpid(), !a.pids.contains(p.pid), isClaudeCode(p.pid) else { continue }
            if kill(p.pid, SIGSTOP) == 0 {
                paused[a.folder, default: [:]][p.pid] = p.name
                n += 1
            }
        }
        if n > 0 { save() }
        return n
    }

    func isClaudeCode(_ pid: pid_t) -> Bool {
        var buf = [CChar](repeating: 0, count: 4096)
        guard proc_pidpath(pid, &buf, UInt32(buf.count)) > 0 else { return false }
        return String(cString: buf).lowercased().contains("claude")
    }

    /// Resume the sessions this app paused in an account; returns how many.
    @discardableResult
    func resume(_ folder: String) -> Int {
        guard let ps = paused.removeValue(forKey: folder) else { return 0 }
        save()
        return ps.keys.filter { kill($0, SIGCONT) == 0 }.count
    }

    /// The user resumed them: they keep running, even over the hard limit, until usage drops below it.
    func resumeByUser(_ a: Account) {
        let levels = prefs.dictionary(forKey: "usageLevels") as? [String: Int] ?? [:]
        if levels.contains(where: { $0.key.hasPrefix(a.folder + "|") && $0.value == 2 }) { overridden.insert(a.folder) }
        resume(a.folder)
        save()
        bar.redraw()
    }

    func resumeAll() {
        for f in Array(paused.keys) { resume(f) }
    }

    /// Whether a process is stopped: for tests.
    static func isStopped(_ pid: pid_t) -> Bool {
        var info = kinfo_proc()
        var size = MemoryLayout<kinfo_proc>.stride
        var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, pid]
        guard sysctl(&mib, 4, &info, &size, nil, 0) == 0, size > 0 else { return false }
        return info.kp_proc.p_stat == SSTOP
    }

    private func save() {
        var out: [String: [String: String]] = [:]
        for (folder, ps) in paused where !ps.isEmpty {
            out[folder] = Dictionary(uniqueKeysWithValues: ps.map { (String($0.key), $0.value) })
        }
        prefs.set(out, forKey: "pausedSessions")
        prefs.set(Array(overridden), forKey: "limitOverridden")
    }

    // MARK: telling the user

    func sessions(_ n: Int) -> String { n == 1 ? L("1 Claude Code session") : L("\(n) Claude Code sessions") }

    func resetText(_ d: Date?) -> String {
        guard let d = d else { return "" }
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .full
        return L(" It resets \(f.localizedString(for: d, relativeTo: Date())).")
    }

    func warned(_ a: Account, _ w: (name: String, percent: Int, resets: Date?), limit: Int) {
        tell("warn-\(a.folder)", L("\(a.title) has used \(w.percent)% of its \(w.name) limit"),
             L("You asked to be told at \(limit)%.") + resetText(w.resets) + L(" Change this in Settings → Accounts."),
             [(L("OK"), {}), (L("Settings…"), { [weak self] in self?.bar.openSettings(select: a.folder) })])
    }

    func hardLimitReached(_ a: Account, _ o: (name: String, percent: Int, resets: Date?), limit: Int,
                          newlyPaused: Int) {
        let n = pausedCount(a.folder)
        let l = limits(a.folder)
        let title = L("\(a.title) reached \(o.percent)% of its \(o.name) limit")
        var text = n > 0 ?
            (n == 1 ?
                L("Its 1 Claude Code session is paused, so it sends no more requests (a command already started ",
                  "finishes first).") :
                L("Its \(n) Claude Code sessions are paused, so they send no more requests (a command already started ",
                  "finishes first).")) :
            L("No Claude Code session is running in it now; any that starts is paused while usage stays at or over ",
            "\(limit)%.")
        text += resetText(o.resets)
        if l.resumeOnReset { text += L(" Paused sessions resume by themselves when usage is below \(limit)% again.") }
        var buttons: [(String, () -> Void)] = [(L("Keep Paused"), {})]
        if n > 0 { buttons.append((L("Resume Now"), { [weak self] in self?.resumeByUser(a) })) }
        buttons.append((L("Settings…"), { [weak self] in self?.bar.openSettings(select: a.folder) }))
        tell("limit-\(a.folder)", title, text, buttons)
    }

    /// A window that stays in front until answered but does not block the app, so usage and sessions keep updating.
    func tell(_ key: String, _ title: String, _ text: String, _ buttons: [(String, () -> Void)]) {
        if printOnly {
            print("alert: \(title). \(text) [\(buttons.map { $0.0 }.joined(separator: "] ["))]")
            return
        }
        close(key)
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = text
        alert.alertStyle = .warning
        var actions: [ButtonAction] = []
        for (t, run) in buttons {
            let b = alert.addButton(withTitle: t)
            let act = ButtonAction { [weak self] in
                self?.close(key)
                run()
            }
            b.target = act
            b.action = #selector(ButtonAction.fire(_:))
            actions.append(act)
        }
        alert.layout()
        shown.append((key, alert, actions))
        let w = alert.window
        w.level = .floating
        w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        w.center()
        NSApp.activate(ignoringOtherApps: true)
        w.makeKeyAndOrderFront(nil)
        NSSound(named: "Funk")?.play()
    }

    func close(_ key: String) {
        for s in shown where s.key == key { s.alert.window.orderOut(nil) }
        shown.removeAll { $0.key == key }
    }
}
