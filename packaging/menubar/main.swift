// Claude Multi Desktop Bar: a menu bar item for the claude-multi-desktop script bundled inside this app.
// It shows the usage Claude Desktop last recorded for each open account, switches between accounts, and installs a
// downloaded Claude update after quitting every account (then reopens them).
// Unofficial; not affiliated with Anthropic. https://github.com/jackson-cmd/claude-multi-desktop  ·  MIT License
import AppKit

// MARK: - What the script reports

struct Account {
    let name: String        // the launcher's name ("Work"), the folder's, or "(default)"
    let state: String       // open, closed or broken
    let launcher: String    // path of the launcher app, or "" when none opens this account
    let folder: String
    let pids: [pid_t]
    let color: NSColor
    let fiveHour: Int?
    let week: Int?
    let recorded: Date?

    var isOpen: Bool { state == "open" }
    var title: String { name == "(default)" ? "Claude" : "Claude \(name)" }
    /// Claude records usage now and then (when it starts, for one); older figures are shown dimmed in the menu bar.
    var isFresh: Bool { recorded.map { Date().timeIntervalSince($0) < 3 * 3600 } ?? false }
}

struct Snapshot {
    var claudePath = ""
    var version = ""
    var update = ""         // version of an update Claude has downloaded, "" when none
    var accounts: [Account] = []
    var problem: String?
}

func color(fromHex hex: String) -> NSColor {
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
            snap.accounts.append(Account(
                name: f[1], state: f[2], launcher: f[3], folder: f[4],
                pids: f[5].split(separator: " ").compactMap { pid_t($0) },
                color: color(fromHex: f[6]), fiveHour: Int(f[7]), week: Int(f[8]),
                recorded: Double(f[9]).map { Date(timeIntervalSince1970: $0) }))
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
        do { try p.run() } catch { return (127, "Could not run \(path): \(error.localizedDescription)") }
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
        case .week: return "Weekly usage"
        case .fiveHour: return "5-hour usage"
        case .open: return "Number of open accounts"
        case .icon: return "Icon only"
        }
    }
}

final class Controller: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let tool = Tool()
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let menu = NSMenu()
    var snap = Snapshot()
    var busy: String?               // "Updating Claude…" while a long command runs
    var timer: Timer?
    let queue = DispatchQueue(label: "status")
    var refreshing = false

    var barShows: BarShows {
        get { BarShows(rawValue: UserDefaults.standard.string(forKey: "barShows") ?? "") ?? .week }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: "barShows"); drawBar() }
    }

    func applicationDidFinishLaunching(_ note: Notification) {
        if let button = item.button {
            button.image = barIcon()
            button.imagePosition = .imageLeading
            button.toolTip = "Claude accounts"
        }
        menu.delegate = self
        menu.autoenablesItems = false
        item.menu = menu
        if LoginItem.isOn { LoginItem.set(true) }   // keep the login item pointing at where this app is now
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in self?.refresh() }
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
        if refreshing { return }
        refreshing = true
        queue.async { [weak self] in
            guard let self = self else { return }
            let r = self.tool.run(["status", "--tsv"])
            var s = parseStatus(r.output)
            if r.status != 0 || s.claudePath.isEmpty {
                s.problem = r.output.trimmingCharacters(in: .whitespacesAndNewlines)
                    .components(separatedBy: "\n").last ?? "Claude.app not found"
            }
            DispatchQueue.main.async {
                self.snap = s
                self.refreshing = false
                self.drawBar()
                self.buildMenu()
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
        if let b = busy {
            put(" " + b)
        } else {
            let open = snap.accounts.filter { $0.isOpen }
            switch barShows {
            case .week, .fiveHour:
                var first = true
                for (a, s) in zip(open, shortNames(open)) {
                    guard let v = (barShows == .week ? a.week : a.fiveHour) else { continue }
                    put(first ? " " : " · ")
                    put("\(s) \(v)%", dim: !a.isFresh)
                    first = false
                }
            case .open:
                if !open.isEmpty { put(" \(open.count)") }
            case .icon:
                break
            }
            if !snap.update.isEmpty { put(" ↑") }
        }
        button.attributedTitle = title
    }

    // MARK: menu

    func menuWillOpen(_ menu: NSMenu) { refresh() }

    func add(_ title: String, _ action: Selector?, key: String = "", enabled: Bool = true,
             to m: NSMenu? = nil) -> NSMenuItem {
        let it = NSMenuItem(title: title, action: action, keyEquivalent: key)
        it.target = self
        it.isEnabled = enabled
        (m ?? menu).addItem(it)
        return it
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
        if let f = a.fiveHour { parts.append("5-hour \(f)%") }
        if let w = a.week { parts.append("week \(w)%") }
        if parts.isEmpty {
            parts.append("no usage recorded yet")
        } else if let d = a.recorded {
            let f = RelativeDateTimeFormatter()
            f.unitsStyle = .abbreviated
            parts.append("recorded \(f.localizedString(for: d, relativeTo: Date()))")
        }
        switch a.state {
        case "open": break
        case "broken": parts.insert("launcher broken", at: 0)
        default: parts.insert("closed", at: 0)
        }
        return parts.joined(separator: " · ")
    }

    func buildMenu() {
        menu.removeAllItems()
        if let p = snap.problem, snap.claudePath.isEmpty {
            _ = add(p, nil, enabled: false)
        } else if let b = busy {
            _ = add(b, nil, enabled: false)
        } else if !snap.update.isEmpty {
            let it = add("Update Claude to \(snap.update) and reopen accounts…", #selector(updateClaude), key: "u")
            it.attributedTitle = NSAttributedString(string: it.title,
                attributes: [.font: NSFont.boldSystemFont(ofSize: NSFont.systemFontSize)])
            _ = add("Claude \(snap.version) is installed", nil, enabled: false)
        } else {
            _ = add("Claude \(snap.version) · no update downloaded", nil, enabled: false)
        }
        menu.addItem(.separator())

        if snap.accounts.isEmpty {
            _ = add("No accounts yet", nil, enabled: false)
        }
        for (i, a) in snap.accounts.enumerated() {
            let it = add(a.title, #selector(pickAccount(_:)), key: i < 9 ? "\(i + 1)" : "")
            it.representedObject = i
            it.image = dot(a.color, filled: a.isOpen)
            let title = NSMutableAttributedString(string: a.title,
                attributes: [.font: NSFont.menuFont(ofSize: 0)])
            title.append(NSAttributedString(string: "\n" + usageLine(a), attributes: [
                .font: NSFont.menuFont(ofSize: NSFont.smallSystemFontSize),
                .foregroundColor: NSColor.secondaryLabelColor,
            ]))
            it.attributedTitle = title
            it.toolTip = a.isOpen ? "Bring this account's window to the front" : "Open this account"
            it.isEnabled = busy == nil
        }
        if !snap.accounts.isEmpty {
            _ = add("Usage is what Claude last recorded for each account.", nil, enabled: false)
        }
        menu.addItem(.separator())

        let idle = busy == nil
        let closed = snap.accounts.filter { $0.state == "closed" }
        _ = add("Open All Accounts", #selector(openAll), enabled: idle && !closed.isEmpty)
        let quitItem = add("Quit", nil, enabled: idle && snap.accounts.contains { $0.isOpen })
        let sub = NSMenu()
        for (i, a) in snap.accounts.enumerated() where a.isOpen {
            let it = add(a.title, #selector(quitAccount(_:)), to: sub)
            it.representedObject = i
        }
        sub.addItem(.separator())
        _ = add("Quit All Accounts", #selector(quitAll), to: sub)
        quitItem.submenu = sub
        menu.addItem(.separator())

        let shows = add("Menu Bar Shows", nil)
        let showsMenu = NSMenu()
        for mode in BarShows.allCases {
            let it = add(mode.label, #selector(pickBarShows(_:)), to: showsMenu)
            it.representedObject = mode.rawValue
            it.state = mode == barShows ? .on : .off
        }
        shows.submenu = showsMenu
        let login = add("Open at Login", #selector(toggleLogin))
        login.state = LoginItem.isOn ? .on : .off
        _ = add("Refresh", #selector(refreshNow), key: "r")
        menu.addItem(.separator())
        _ = add("Quit Claude Multi Desktop Bar", #selector(quitBar), key: "q")
    }

    // MARK: actions

    @objc func refreshNow() { refresh() }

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
        if a.state == "broken" {
            alert("\(a.title) cannot open", "Its launcher opens a Claude.app that is no longer there. " +
                  "Repair it in Terminal with: claude-multi-desktop doctor --fix")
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
            p.arguments = ["-n", "-a", snap.claudePath, "--args", "--user-data-dir=\(a.folder)"]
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

    @objc func quitAccount(_ sender: NSMenuItem) {
        guard let a = account(sender) else { return }
        for pid in a.pids { kill(pid, SIGTERM) }   // as Cmd-Q does: Claude saves its state and closes
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in self?.refresh() }
    }

    @objc func quitAll() {
        runLong("Quitting…", ["quit", "--all"]) { [weak self] status, output in
            if status != 0 { self?.alert("Some accounts did not quit", output) }
        }
    }

    @objc func updateClaude() {
        let open = snap.accounts.filter { $0.isOpen }.map { $0.title }
        let a = NSAlert()
        a.messageText = "Update Claude to \(snap.update)?"
        a.informativeText = (open.isEmpty ? "No Claude window is open." :
            "Claude quits in every account first (\(open.joined(separator: ", "))), the way ⌘Q does, " +
            "and those accounts open again after the update.") +
            "\n\nIf a window asks about unsaved work, answer it; nothing is installed until every window has closed."
        a.addButton(withTitle: "Update")
        a.addButton(withTitle: "Cancel")
        NSApp.activate(ignoringOtherApps: true)
        guard a.runModal() == .alertFirstButtonReturn else { return }
        runLong("Updating Claude…", ["update", "--yes"]) { [weak self] status, output in
            let lines = output.components(separatedBy: "\n").filter { !$0.isEmpty && !$0.hasPrefix("Checking") }
            if status == 0 {
                self?.notify("Claude is updated", lines.joined(separator: "\n"))
            } else {
                self?.alert("Claude was not updated", lines.joined(separator: "\n"))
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
            self.item.button?.toolTip = "Claude accounts"
            self.drawBar(); self.buildMenu()
        }
    }
}

/// Prints what the menu bar item and its menu show right now, then exits: for tests, and for a look without a screen.
func printMenu(_ c: Controller) {
    let r = c.tool.run(["status", "--tsv"])
    c.snap = parseStatus(r.output)
    c.drawBar()
    c.buildMenu()
    let bar = c.item.button?.attributedTitle ?? NSAttributedString()
    var shown = ""
    bar.enumerateAttributes(in: NSRange(location: 0, length: bar.length)) { attrs, range, _ in
        let s = (bar.string as NSString).substring(with: range)
        shown += attrs[.foregroundColor] == nil ? s : "{dim:\(s)}"
    }
    print("bar: [\(shown)]")
    func dump(_ m: NSMenu, _ indent: String) {
        for it in m.items {
            if it.isSeparatorItem { print(indent + "----"); continue }
            let title = (it.attributedTitle?.string ?? it.title).replacingOccurrences(of: "\n", with: "\n" + indent + "    ")
            let mark = it.state == .on ? "✓ " : ""
            let key = it.keyEquivalent.isEmpty ? "" : "  ⌘" + it.keyEquivalent.uppercased()
            print(indent + mark + title + (it.isEnabled ? "" : "  (disabled)") + key)
            if let sub = it.submenu { dump(sub, indent + "    ") }
        }
    }
    dump(c.menu, "")
}

let app = NSApplication.shared
let controller = Controller()
if CommandLine.arguments.contains("--print-menu") {
    printMenu(controller)
    exit(0)
}
app.delegate = controller
app.setActivationPolicy(.accessory)
app.run()
