// Updates of Claude Multi Desktop Bar itself. Once a day (unless turned off in Settings → General) it asks GitHub for
// the newest release of the project; nothing about the user or their accounts is sent. When there is a newer version
// it shows the release notes and offers to install it, skip it or be reminded later; it can also download and
// install updates by itself. An update is the release's disk image: its SHA-256 must match the checksum GitHub lists
// for it, and the app inside must carry this app's identity, the expected version and a valid signature before it
// replaces this copy. The app is then opened again.
// Unofficial; not affiliated with Anthropic. https://github.com/jackson-cmd/claude-multi-desktop  ·  MIT License
import AppKit
import CryptoKit

struct Release {
    let version: String
    let notes: String       // the release notes up to the install instructions every release repeats
    let page: String
    let dmg: URL?
    let dmgSize: Int
    let digest: String?     // the disk image's SHA-256 as GitHub lists it, in hex
    let pkg: URL?
}

struct UpdateError: LocalizedError {
    let errorDescription: String?
    init(_ text: String) { errorDescription = text }
}

func versionIsNewer(_ a: String, than b: String) -> Bool {
    func parts(_ s: String) -> [Int] { s.split(separator: ".").map { Int($0.prefix { $0.isNumber }) ?? 0 } }
    let x = parts(a), y = parts(b)
    for i in 0..<max(x.count, y.count) {
        let p = i < x.count ? x[i] : 0, q = i < y.count ? y[i] : 0
        if p != q { return p > q }
    }
    return false
}

/// Reads GitHub's answer for the latest release (drafts and pre-releases are never offered).
func parseRelease(_ data: Data) -> Release? {
    guard let j = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
          let tag = j["tag_name"] as? String, j["draft"] as? Bool != true, j["prerelease"] as? Bool != true
    else { return nil }
    let v = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
    var dmg: URL?, pkg: URL?, size = 0, digest: String?
    for a in j["assets"] as? [[String: Any]] ?? [] {
        guard let name = a["name"] as? String,
              let url = (a["browser_download_url"] as? String).flatMap(URL.init(string:)) else { continue }
        if name == "claude-multi-desktop-\(v).dmg" {
            dmg = url
            size = a["size"] as? Int ?? 0
            if let d = a["digest"] as? String, d.hasPrefix("sha256:") { digest = String(d.dropFirst(7)).lowercased() }
        } else if name == "claude-multi-desktop-\(v).pkg" {
            pkg = url
        }
    }
    return Release(version: v, notes: releaseNotes(j["body"] as? String ?? ""), page: j["html_url"] as? String ?? "",
                   dmg: dmg, dmgSize: size, digest: digest, pkg: pkg)
}

func releaseNotes(_ body: String) -> String {
    var out: [String] = []
    for line in body.replacingOccurrences(of: "\r", with: "").components(separatedBy: "\n") {
        let t = line.trimmingCharacters(in: .whitespaces)
        if t.hasPrefix("### Install") || t.hasPrefix("## Install") || t == "---" { break }
        out.append(line)
    }
    return out.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
}

/// Release notes for the update window: headings bold, list items with bullets, bold, code and links kept.
func renderNotes(_ md: String) -> NSAttributedString {
    let out = NSMutableAttributedString()
    let size = NSFont.systemFontSize
    let para = NSMutableParagraphStyle()
    para.paragraphSpacing = 5
    for raw in md.components(separatedBy: "\n") {
        var line = raw
        var font = NSFont.systemFont(ofSize: size)
        if let r = line.range(of: "^#{1,6} +", options: .regularExpression) {
            line.removeSubrange(r)
            font = NSFont.boldSystemFont(ofSize: size + 1)
        } else if let r = line.range(of: "^ *[-*] +", options: .regularExpression) {
            line.replaceSubrange(r, with: "•  ")
        }
        let opts = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        let piece = (try? NSMutableAttributedString(markdown: line, options: opts)) ?? NSMutableAttributedString(string: line)
        let all = NSRange(location: 0, length: piece.length)
        piece.addAttributes([.font: font, .foregroundColor: NSColor.labelColor, .paragraphStyle: para], range: all)
        piece.enumerateAttribute(.inlinePresentationIntent, in: all) { v, r, _ in
            guard let n = v as? NSNumber else { return }
            let intent = InlinePresentationIntent(rawValue: n.uintValue)
            if intent.contains(.stronglyEmphasized) {
                piece.addAttribute(.font, value: NSFont.boldSystemFont(ofSize: font.pointSize), range: r)
            }
            if intent.contains(.code) {
                piece.addAttribute(.font, value: NSFont.monospacedSystemFont(ofSize: font.pointSize - 1, weight: .regular),
                                   range: r)
            }
        }
        out.append(piece)
        out.append(NSAttributedString(string: "\n", attributes: [.font: font, .paragraphStyle: para]))
    }
    return out
}

final class Updater: NSObject, URLSessionDownloadDelegate {
    static let feed = ProcessInfo.processInfo.environment["CMD_BAR_RELEASES_URL"] ??
        "https://api.github.com/repos/jackson-cmd/claude-multi-desktop/releases/latest"
    static let appName = "Claude Multi Desktop Bar"

    unowned let bar: Controller
    private(set) var available: Release?    // a release newer than this app
    private(set) var staged: URL?           // its app, downloaded and checked, waiting to replace this one
    private(set) var stagedVersion = ""
    private(set) var checking = false
    private(set) var working = false        // downloading or installing
    private(set) var lastError: String?
    var window: UpdateWindow?
    private var timer: Timer?
    private var onProgress: ((Double) -> Void)?
    private var onDownloaded: ((Result<URL, Error>) -> Void)?
    private var downloadSession: URLSession?

    init(bar: Controller) {
        self.bar = bar
        super.init()
    }

    var current: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0" }
    var autoCheck: Bool {
        get { prefs.object(forKey: "updateAutoCheck") as? Bool ?? true }
        set { prefs.set(newValue, forKey: "updateAutoCheck") }
    }
    var autoInstall: Bool {
        get { prefs.bool(forKey: "updateAutoInstall") }
        set { prefs.set(newValue, forKey: "updateAutoInstall") }
    }
    var lastCheck: Date? { prefs.object(forKey: "updateLastCheck") as? Date }
    var skipped: String? { prefs.string(forKey: "updateSkipped") }
    /// The release to point at in the menu: one the user has not skipped.
    var offered: Release? { available.flatMap { $0.version == skipped ? nil : $0 } }

    func start() {
        cleanUp()
        if let from = prefs.string(forKey: "updatedFrom") {
            prefs.removeObject(forKey: "updatedFrom")
            if from != current { bar.showFlash(L("Updated to \(current)"), seconds: 8) }
        }
        timer = Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in self?.checkIfDue() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 20) { [weak self] in self?.checkIfDue() }
    }

    func checkIfDue() {
        guard autoCheck, !checking, !working, staged == nil else { return }
        if let l = lastCheck, Date().timeIntervalSince(l) < 23 * 3600 { return }
        check(userInitiated: false)
    }

    /// Ask GitHub for the newest release. A check the user asked for always answers; a daily one speaks only when
    /// there is a version the user has not skipped or postponed.
    func check(userInitiated: Bool, done: (() -> Void)? = nil) {
        guard !checking else { return }
        checking = true
        bar.redraw()
        fetch { [weak self] result in
            guard let self = self else { return }
            self.checking = false
            prefs.set(Date(), forKey: "updateLastCheck")
            switch result {
            case .failure(let e):
                self.lastError = e.localizedDescription
                if userInitiated { self.bar.alert(L("Could not check for updates"), e.localizedDescription) }
            case .success(let r):
                self.lastError = nil
                if let r = r, versionIsNewer(r.version, than: self.current) {
                    self.available = r
                    let postponed = (prefs.object(forKey: "updateRemindAfter") as? Date ?? .distantPast) > Date()
                    if userInitiated {
                        self.showWindow()
                    } else if r.version != self.skipped && !postponed {
                        if self.autoInstall { self.prepareQuietly(r) } else { self.showWindow() }
                    }
                } else {
                    self.available = nil
                    if userInitiated {
                        self.bar.alert(L("Claude Multi Desktop Bar is up to date"),
                                       L("Version \(self.current) is the newest version."))
                    }
                }
            }
            self.bar.redraw()
            done?()
        }
    }

    func fetch(_ done: @escaping (Result<Release?, Error>) -> Void) {
        guard let url = URL(string: Updater.feed) else { return done(.failure(UpdateError(L("Bad address")))) }
        var req = URLRequest(url: url, timeoutInterval: 30)
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        req.setValue("Claude-Multi-Desktop-Bar/\(current)", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: req) { data, resp, err in
            let result: Result<Release?, Error>
            if let err = err {
                result = .failure(err)
            } else if let h = resp as? HTTPURLResponse, h.statusCode != 200 {
                result = .failure(UpdateError(L("GitHub answered with status \(h.statusCode). Try again later.")))
            } else {
                result = .success(data.flatMap(parseRelease))
            }
            DispatchQueue.main.async { done(result) }
        }.resume()
    }

    func showWindow() {
        guard let r = available else { return }
        if window?.release.version != r.version { window = UpdateWindow(updater: self, release: r) }
        window?.showWindow(nil)
        window?.window?.center()
        NSApp.activate(ignoringOtherApps: true)
        window?.window?.makeKeyAndOrderFront(nil)
    }

    func skip(_ r: Release) {
        prefs.set(r.version, forKey: "updateSkipped")
        bar.redraw()
    }

    func remindLater() {
        prefs.set(Date().addingTimeInterval(24 * 3600), forKey: "updateRemindAfter")
    }

    // MARK: downloading and checking

    /// Download the release's disk image, check it, and copy its app next to this one, ready to replace it.
    func prepare(_ r: Release, progress: @escaping (Double) -> Void, done: @escaping (Result<URL, Error>) -> Void) {
        guard !working else { return }
        guard let dmg = r.dmg else { return done(.failure(UpdateError(L("This release has no disk image.")))) }
        working = true
        download(dmg, progress: progress) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure(let e):
                self.working = false
                done(.failure(e))
            case .success(let file):
                DispatchQueue.global().async {
                    let staged = Result { try self.stage(file, r) }
                    try? FileManager.default.removeItem(at: file)
                    DispatchQueue.main.async {
                        self.working = false
                        if case .success(let u) = staged { self.staged = u; self.stagedVersion = r.version }
                        self.bar.redraw()
                        done(staged)
                    }
                }
            }
        }
    }

    /// For automatic updates: get it ready without asking, and install it when the app quits or the user restarts it
    /// from the menu.
    func prepareQuietly(_ r: Release) {
        prepare(r, progress: { _ in }) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success: self.bar.showFlash(L("Update \(r.version) is ready"), seconds: 6)
            case .failure(let e): self.lastError = e.localizedDescription; self.showWindow()
            }
        }
    }

    func download(_ url: URL, progress: @escaping (Double) -> Void, done: @escaping (Result<URL, Error>) -> Void) {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("claude-multi-desktop-update")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let dest = dir.appendingPathComponent(url.lastPathComponent)
        try? FileManager.default.removeItem(at: dest)
        if url.isFileURL {   // tests
            let r = Result { () -> URL in try FileManager.default.copyItem(at: url, to: dest); return dest }
            DispatchQueue.main.async { progress(1); done(r) }
            return
        }
        onProgress = progress
        onDownloaded = { r in done(r.map { tmp in
            (try? FileManager.default.moveItem(at: tmp, to: dest)).map { dest } ?? tmp
        }) }
        let s = URLSession(configuration: .default, delegate: self, delegateQueue: .main)
        downloadSession = s
        var req = URLRequest(url: url, timeoutInterval: 60)
        req.setValue("Claude-Multi-Desktop-Bar/\(current)", forHTTPHeaderField: "User-Agent")
        s.downloadTask(with: req).resume()
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64,
                    totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        if totalBytesExpectedToWrite > 0 { onProgress?(Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)) }
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        // The file is gone once this returns: keep it.
        let keep = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".dmg")
        if let h = downloadTask.response as? HTTPURLResponse, h.statusCode != 200 {
            onDownloaded?(.failure(UpdateError(L("The download failed (status \(h.statusCode))."))))
        } else if (try? FileManager.default.moveItem(at: location, to: keep)) != nil {
            onDownloaded?(.success(keep))
        } else {
            onDownloaded?(.failure(UpdateError(L("Could not keep the download."))))
        }
        onDownloaded = nil
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if let e = error { onDownloaded?(.failure(e)); onDownloaded = nil }
        session.finishTasksAndInvalidate()
        downloadSession = nil
    }

    func cancel() {
        downloadSession?.invalidateAndCancel()
        downloadSession = nil
        onDownloaded = nil
        working = false
    }

    /// Where an update waits: a folder next to this app, so that putting it in place is a rename on one disk.
    var stagingFolder: URL {
        URL(fileURLWithPath: Bundle.main.bundlePath).deletingLastPathComponent()
            .appendingPathComponent(".claude-multi-desktop-bar-update")
    }

    var canReplaceItself: Bool {
        let fm = FileManager.default
        let app = Bundle.main.bundlePath
        return fm.isWritableFile(atPath: (app as NSString).deletingLastPathComponent) &&
            fm.isWritableFile(atPath: app) && fm.isWritableFile(atPath: app + "/Contents")
    }

    /// Check the disk image and copy its app to the staging folder. Runs off the main thread.
    func stage(_ dmg: URL, _ r: Release) throws -> URL {
        guard let want = r.digest else {
            throw UpdateError(L("GitHub lists no checksum for this release, so it cannot be checked."))
        }
        let data = try Data(contentsOf: dmg, options: .mappedIfSafe)
        if r.dmgSize > 0 && data.count != r.dmgSize { throw UpdateError(L("The download is incomplete.")) }
        let got = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        guard got == want else { throw UpdateError(L("The download does not match the checksum GitHub lists for it.")) }
        guard canReplaceItself else {
            throw UpdateError(L("This copy of the app cannot be replaced without an administrator password (it was ",
                              "installed by the Mac installer)."))
        }

        let mounts = FileManager.default.temporaryDirectory.appendingPathComponent("claude-multi-desktop-mount")
        try? FileManager.default.createDirectory(at: mounts, withIntermediateDirectories: true)
        let attach = run("/usr/bin/hdiutil", ["attach", "-nobrowse", "-readonly", "-noautoopen", "-noverify",
                                              "-mountrandom", mounts.path, "-plist", dmg.path])
        guard attach.status == 0,
              let plist = try? PropertyListSerialization.propertyList(from: Data(attach.output.utf8), format: nil)
                as? [String: Any],
              let mount = (plist["system-entities"] as? [[String: Any]])?.compactMap({ $0["mount-point"] as? String }).first
        else { throw UpdateError(L("Could not open the disk image.")) }
        defer { _ = run("/usr/bin/hdiutil", ["detach", "-force", mount]) }

        let app = URL(fileURLWithPath: mount).appendingPathComponent(Updater.appName + ".app")
        guard let info = NSDictionary(contentsOf: app.appendingPathComponent("Contents/Info.plist")) else {
            throw UpdateError(L("The disk image has no \(Updater.appName)."))
        }
        guard info["CFBundleIdentifier"] as? String == Bundle.main.bundleIdentifier else {
            throw UpdateError(L("The app in the disk image is not \(Updater.appName)."))
        }
        guard info["CFBundleShortVersionString"] as? String == r.version else {
            throw UpdateError(L("The app in the disk image is not version \(r.version)."))
        }
        guard run("/usr/bin/codesign", ["--verify", "--deep", "--strict", app.path]).status == 0 else {
            throw UpdateError(L("The app in the disk image has a broken signature."))
        }
        let folder = stagingFolder
        try? FileManager.default.removeItem(at: folder)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let dest = folder.appendingPathComponent(Updater.appName + ".app")
        guard run("/usr/bin/ditto", [app.path, dest.path]).status == 0 else {
            throw UpdateError(L("Could not copy the new version next to this one."))
        }
        return dest
    }

    /// Put the staged version in place of this app, then (when asked) quit and open it.
    func install(relaunch: Bool) throws {
        guard let new = staged else { return }
        let target = URL(fileURLWithPath: Bundle.main.bundlePath)
        _ = try FileManager.default.replaceItemAt(target, withItemAt: new)
        staged = nil
        try? FileManager.default.removeItem(at: stagingFolder)
        prefs.set(current, forKey: "updatedFrom")
        prefs.removeObject(forKey: "updateSkipped")
        guard relaunch else { return }
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/sh")
        p.arguments = ["-c", "while kill -0 \(getpid()) 2>/dev/null; do sleep 0.2; done; /usr/bin/open \"$0\"",
                       target.path]
        try p.run()
        NSApp.terminate(nil)
    }

    /// An automatic update goes in when the app quits.
    func installOnQuit() {
        if staged != nil { try? install(relaunch: false) }
    }

    /// An update left half-way (the app quit while downloading) is thrown away.
    func cleanUp() {
        if staged == nil { try? FileManager.default.removeItem(at: stagingFolder) }
    }

    private func run(_ exe: String, _ args: [String]) -> (status: Int32, output: String) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: exe)
        p.arguments = args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = FileHandle.nullDevice
        do { try p.run() } catch { return (127, "") }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return (p.terminationStatus, String(decoding: data, as: UTF8.self))
    }
}

// MARK: - The update window

final class UpdateWindow: NSWindowController {
    unowned let updater: Updater
    let release: Release
    let auto = checkbox(L("Automatically download and install updates in the future"))
    let status = label("", secondary: true)
    let progress = NSProgressIndicator()
    var skip: NSButton!
    var later: NSButton!
    var install: NSButton!

    init(updater: Updater, release: Release) {
        self.updater = updater
        self.release = release
        let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 580, height: 440),
                         styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
        w.title = L("Software Update")
        w.minSize = NSSize(width: 480, height: 360)
        super.init(window: w)
        build()
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    func build() {
        guard let root = window?.contentView else { return }
        let icon = NSImageView(image: NSApp.applicationIconImage ?? NSImage())
        icon.widthAnchor.constraint(equalToConstant: 64).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 64).isActive = true
        let title = label(L("A new version of Claude Multi Desktop Bar is available!"), size: 15, weight: .semibold)
        let sub = label(L("Version \(release.version) is available; you have \(updater.current). Would you like to ",
                        "install it now?"), wraps: true)
        let notesTitle = label(L("Release Notes:"), weight: .semibold)
        let text = NSTextView()
        text.isEditable = false
        text.textContainerInset = NSSize(width: 8, height: 8)
        text.textStorage?.setAttributedString(renderNotes(release.notes.isEmpty ?
            L("No release notes.") : release.notes))
        text.autoresizingMask = [.width]
        let scroll = NSScrollView()
        scroll.documentView = text
        scroll.hasVerticalScroller = true
        scroll.borderType = .bezelBorder
        text.minSize = NSSize(width: 0, height: 0)
        text.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        text.isVerticallyResizable = true
        text.textContainer?.widthTracksTextView = true
        auto.state = updater.autoInstall ? .on : .off
        auto.target = self
        auto.action = #selector(toggleAuto)
        progress.style = .bar
        progress.isIndeterminate = false
        progress.minValue = 0
        progress.maxValue = 1
        progress.isHidden = true
        status.lineBreakMode = .byTruncatingTail
        skip = button(L("Skip This Version"), self, #selector(skipIt))
        later = button(L("Remind Me Later"), self, #selector(remindLater))
        install = button(L("Install Update"), self, #selector(installIt))
        install.keyEquivalent = "\r"
        let gap = NSView()
        gap.setContentHuggingPriority(.defaultLow, for: .horizontal)
        let buttons = hstack([skip, gap, later, install])

        let texts = NSStackView(views: [title, sub])
        texts.orientation = .vertical
        texts.alignment = .leading
        texts.spacing = 4
        let head = hstack([icon, texts], spacing: 14)
        head.alignment = .top
        let stack = NSStackView(views: [head, notesTitle, scroll, auto, hstack([progress, status]), buttons])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: root.topAnchor, constant: 20),
            stack.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -20),
            scroll.widthAnchor.constraint(equalTo: stack.widthAnchor),
            scroll.heightAnchor.constraint(greaterThanOrEqualToConstant: 160),
            buttons.widthAnchor.constraint(equalTo: stack.widthAnchor),
            progress.widthAnchor.constraint(equalToConstant: 200),
            sub.widthAnchor.constraint(lessThanOrEqualToConstant: 440),
        ])
        if updater.stagedVersion == release.version { readyToInstall() }
    }

    @objc func toggleAuto() { updater.autoInstall = auto.state == .on }

    @objc func skipIt() {
        updater.skip(release)
        close()
    }

    @objc func remindLater() {
        updater.remindLater()
        close()
    }

    func readyToInstall() {
        progress.isHidden = true
        status.stringValue = L("Ready to install.")
        install.title = L("Install and Relaunch")
        install.isEnabled = true
    }

    @objc func installIt() {
        if updater.stagedVersion == release.version {
            do { try updater.install(relaunch: true) } catch { failed(error) }
            return
        }
        install.isEnabled = false
        skip.isEnabled = false
        progress.isHidden = false
        progress.doubleValue = 0
        status.stringValue = L("Downloading…")
        let total = release.dmgSize
        updater.prepare(release, progress: { [weak self] f in
            guard let self = self else { return }
            self.progress.doubleValue = f
            if total > 0 {
                let fmt = ByteCountFormatter()
                let got = fmt.string(fromByteCount: Int64(Double(total) * f))
                self.status.stringValue = L("Downloading… \(got) of \(fmt.string(fromByteCount: Int64(total)))")
            }
            if f >= 1 { self.status.stringValue = L("Checking the download…") }
        }) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success:
                self.status.stringValue = L("Installing…")
                do { try self.updater.install(relaunch: true) } catch { self.failed(error) }
            case .failure(let e):
                self.failed(e)
            }
        }
    }

    func failed(_ e: Error) {
        progress.isHidden = true
        status.stringValue = ""
        skip.isEnabled = true
        install.isEnabled = true
        install.title = L("Try Again")
        let a = NSAlert()
        a.messageText = L("The update was not installed")
        a.informativeText = e.localizedDescription + (release.pkg == nil ? "" :
            L("\n\nYou can install it with the Mac installer instead, which asks for your password."))
        if release.pkg != nil { a.addButton(withTitle: L("Download the Installer")) }
        a.addButton(withTitle: L("Open the Release Page"))
        a.addButton(withTitle: L("Cancel"))
        guard let w = window else { return }
        a.beginSheetModal(for: w) { [weak self] r in
            guard let self = self else { return }
            let first = r == .alertFirstButtonReturn, second = r == .alertSecondButtonReturn
            if let pkg = self.release.pkg, first {
                NSWorkspace.shared.open(pkg)
            } else if (self.release.pkg == nil && first) || (self.release.pkg != nil && second),
                      let u = URL(string: self.release.page) {
                NSWorkspace.shared.open(u)
            }
        }
    }
}
