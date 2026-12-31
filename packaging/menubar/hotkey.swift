// A keyboard shortcut that opens this app's menu from any app, set in Settings → General. It uses the system hot key
// service, which needs no Accessibility access. Off until the user records one.
// Unofficial; not affiliated with Anthropic. https://github.com/jackson-cmd/claude-multi-desktop  ·  MIT License
import AppKit
import Carbon.HIToolbox

struct Shortcut: Equatable {
    var keyCode: UInt32
    var modifiers: UInt         // NSEvent.ModifierFlags of ⌃ ⌥ ⇧ ⌘
    var key: String             // how the key is written: "C", "Space", "F5"

    var flags: NSEvent.ModifierFlags { NSEvent.ModifierFlags(rawValue: modifiers) }

    var display: String {
        var s = ""
        if flags.contains(.control) { s += "⌃" }
        if flags.contains(.option) { s += "⌥" }
        if flags.contains(.shift) { s += "⇧" }
        if flags.contains(.command) { s += "⌘" }
        return s + key
    }

    var carbonModifiers: UInt32 {
        var m: UInt32 = 0
        if flags.contains(.command) { m |= UInt32(cmdKey) }
        if flags.contains(.option) { m |= UInt32(optionKey) }
        if flags.contains(.control) { m |= UInt32(controlKey) }
        if flags.contains(.shift) { m |= UInt32(shiftKey) }
        return m
    }

    static func load() -> Shortcut? {
        guard let d = prefs.dictionary(forKey: "shortcut"), let code = d["keyCode"] as? Int,
              let mods = d["modifiers"] as? Int, let key = d["key"] as? String else { return nil }
        return Shortcut(keyCode: UInt32(code), modifiers: UInt(mods), key: key)
    }

    static func save(_ s: Shortcut?) {
        if let s = s {
            prefs.set(["keyCode": Int(s.keyCode), "modifiers": Int(s.modifiers), "key": s.key], forKey: "shortcut")
        } else {
            prefs.removeObject(forKey: "shortcut")
        }
    }

    static func keyName(_ e: NSEvent) -> String {
        let named: [Int: String] = [
            kVK_Space: L("Space"), kVK_Return: "↩", kVK_Tab: "⇥", kVK_Delete: "⌫", kVK_ForwardDelete: "⌦",
            kVK_LeftArrow: "←", kVK_RightArrow: "→", kVK_UpArrow: "↑", kVK_DownArrow: "↓",
            kVK_Home: "↖", kVK_End: "↘", kVK_PageUp: "⇞", kVK_PageDown: "⇟",
            kVK_F1: "F1", kVK_F2: "F2", kVK_F3: "F3", kVK_F4: "F4", kVK_F5: "F5", kVK_F6: "F6", kVK_F7: "F7",
            kVK_F8: "F8", kVK_F9: "F9", kVK_F10: "F10", kVK_F11: "F11", kVK_F12: "F12",
        ]
        if let n = named[Int(e.keyCode)] { return n }
        return (e.charactersIgnoringModifiers ?? "?").uppercased()
    }
}

enum HotKey {
    static var action: (() -> Void)?
    private static var ref: EventHotKeyRef?
    private static var handlerInstalled = false

    /// Register the shortcut (or none); false when another app already uses it.
    @discardableResult
    static func register(_ s: Shortcut?) -> Bool {
        if let r = ref { UnregisterEventHotKey(r); ref = nil }
        guard let s = s else { return true }
        if !handlerInstalled {
            var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
            InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
                DispatchQueue.main.async { HotKey.action?() }
                return noErr
            }, 1, &spec, nil, nil)
            handlerInstalled = true
        }
        let id = EventHotKeyID(signature: OSType(0x434D_4442), id: 1)   // "CMDB"
        return RegisterEventHotKey(s.keyCode, s.carbonModifiers, id, GetApplicationEventTarget(), 0, &ref) == noErr
    }
}

/// A button that records a shortcut: click it, then press the keys. Esc stops, Delete clears.
final class ShortcutRecorder: NSButton {
    var shortcut: Shortcut? { didSet { showTitle() } }
    var onChange: ((Shortcut?) -> Void)?
    private var monitor: Any?

    convenience init(shortcut: Shortcut?) {
        self.init(frame: .zero)
        bezelStyle = .rounded
        target = self
        action = #selector(toggle)
        self.shortcut = shortcut
        showTitle()
    }

    @objc func toggle() { monitor == nil ? start() : stop() }

    func start() {
        title = L("Type a shortcut…")
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] e in
            guard let self = self else { return e }
            let mods = e.modifierFlags.intersection([.command, .option, .control, .shift])
            let code = Int(e.keyCode)
            if code == kVK_Escape { self.stop(); return nil }
            if (code == kVK_Delete || code == kVK_ForwardDelete) && mods.isEmpty { self.finish(nil); return nil }
            guard !mods.intersection([.command, .option, .control]).isEmpty else { NSSound.beep(); return nil }
            self.finish(Shortcut(keyCode: UInt32(e.keyCode), modifiers: mods.rawValue, key: Shortcut.keyName(e)))
            return nil
        }
    }

    func finish(_ s: Shortcut?) {
        shortcut = s
        stop()
        onChange?(s)
    }

    func stop() {
        if let m = monitor { NSEvent.removeMonitor(m) }
        monitor = nil
        showTitle()
    }

    func showTitle() { title = shortcut?.display ?? L("Record Shortcut") }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil { stop() }
    }
}
