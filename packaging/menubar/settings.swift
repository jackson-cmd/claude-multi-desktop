// The Settings window of Claude Multi Desktop Bar: every account with its name, icon, sign-in and folder, where an
// account is renamed, restyled or removed; the app's own preferences; and where the project lives. Everything it
// changes goes through the bundled claude-multi-desktop script, as the command line would.
// Unofficial; not affiliated with Anthropic. https://github.com/jackson-cmd/claude-multi-desktop  ·  MIT License
import AppKit
import UniformTypeIdentifiers

/// Marks the checkboxes, so that printSettings can show them as boxes.
let checkboxID = NSUserInterfaceItemIdentifier("checkbox")

func checkbox(_ title: String) -> NSButton {
    let b = NSButton(checkboxWithTitle: title, target: nil, action: nil)
    b.identifier = checkboxID
    return b
}

/// The colours the script picks from for a new launcher, in its order.
let launcherPalette = ["3B6FD8", "2E9D6A", "7A5AE0", "1F9AA8", "D2504B", "C98A12", "C8508A", "5C6470"]

let signInTip = L("Log in with your email address, not Continue with Google. Claude emails a link: open it on your ",
    "phone, pasted into the browser's address bar, and type the code that page shows into this account's window. ",
    "The link clicked on this Mac, or Google, can hand the sign-in to another account's window. You log in once; ",
    "after that the account stays signed in.")

/// The same for an account that was never signed in. A text of its own: other languages cannot join the two halves.
let signInFirst = L("Not signed in yet. Click Open, then log in with your email address, not Continue with Google. ",
    "Claude emails a link: open it on your phone, pasted into the browser's address bar, and type the code that page ",
    "shows into this account's window. The link clicked on this Mac, or Google, can hand the sign-in to another ",
    "account's window. You log in once; after that the account stays signed in.")

func hex(of c: NSColor) -> String? {
    guard let s = c.usingColorSpace(.sRGB) else { return nil }
    func byte(_ v: CGFloat) -> Int { max(0, min(255, Int((v * 255).rounded()))) }
    return String(format: "%02X%02X%02X", byte(s.redComponent), byte(s.greenComponent), byte(s.blueComponent))
}

func label(_ text: String, size: CGFloat = NSFont.systemFontSize, weight: NSFont.Weight = .regular,
           secondary: Bool = false, wraps: Bool = false) -> NSTextField {
    let l = wraps ? NSTextField(wrappingLabelWithString: text) : NSTextField(labelWithString: text)
    l.font = NSFont.systemFont(ofSize: size, weight: weight)
    if secondary { l.textColor = .secondaryLabelColor }
    l.isSelectable = wraps
    return l
}

func small(_ text: String) -> NSTextField {
    label(text, size: NSFont.smallSystemFontSize, secondary: true, wraps: true)
}

func hstack(_ views: [NSView], spacing: CGFloat = 8) -> NSStackView {
    let s = NSStackView(views: views)
    s.orientation = .horizontal
    s.alignment = .centerY
    s.spacing = spacing
    return s
}

func button(_ title: String, _ target: AnyObject, _ action: Selector) -> NSButton {
    let b = NSButton(title: title, target: target, action: action)
    b.bezelStyle = .rounded
    return b
}

/// The width of every pane of the Settings window, so that switching panes changes only the height.
let paneWidth: CGFloat = 680

/// What a row of the accounts list carries while it is dragged to another place: the account's folder.
let accountRowType = NSPasteboard.PasteboardType("io.github.jackson-cmd.claude-multi-desktop.account")

/// A view whose content starts at the top, for a page in a scroll view.
final class FlippedView: NSView {
    override var isFlipped: Bool { true }
}

/// A round colour button; the launcher's current colour has a ring.
final class Swatch: NSButton {
    var hex = ""
    var chosen = false

    convenience init(hex: String, target: AnyObject, action: Selector) {
        self.init(frame: NSRect(x: 0, y: 0, width: 22, height: 22))
        self.hex = hex
        self.target = target
        self.action = action
        isBordered = false
        title = ""
        toolTip = "#" + hex
        setButtonType(.momentaryChange)
        widthAnchor.constraint(equalToConstant: 22).isActive = true
        heightAnchor.constraint(equalToConstant: 22).isActive = true
    }

    override func draw(_ dirtyRect: NSRect) {
        let dot = bounds.insetBy(dx: 4, dy: 4)
        claudeColor(fromHex: hex).withAlphaComponent(isEnabled ? 1 : 0.35).setFill()
        NSBezierPath(ovalIn: dot).fill()
        if chosen {
            NSColor.labelColor.setStroke()
            let ring = NSBezierPath(ovalIn: bounds.insetBy(dx: 1, dy: 1))
            ring.lineWidth = 1.5
            ring.stroke()
        }
    }
}

/// The fields of Add Account…: a name, an icon style, how to log in, and (when other accounts are open) whether to
/// close them while logging in.
struct AddAccountForm {
    let view = NSStackView()
    let field = NSTextField()
    let icon = NSPopUpButton()
    let closeOthers = checkbox(L("Close the other accounts while I log in"))

    init(othersOpen: Bool) {
        let width: CGFloat = 340
        view.orientation = .vertical
        view.alignment = .leading
        view.spacing = 8
        field.placeholderString = "Work"
        icon.addItems(withTitles: [L("Coloured letter"), L("Claude icon with a letter badge")])
        let tip = small(signInTip)
        view.addArrangedSubview(field)
        view.addArrangedSubview(hstack([label(L("Icon:")), icon]))
        view.addArrangedSubview(tip)
        closeOthers.state = .off
        var last: NSView = tip
        if othersOpen {
            let hint = small(L("If the login still lands in another account's window, use this. They quit as with ⌘Q ",
                             "and open again once you are logged in."))
            view.addArrangedSubview(closeOthers)
            view.addArrangedSubview(hint)
            last = hint
        }
        for v in [field, tip, last] { v.widthAnchor.constraint(equalToConstant: width).isActive = true }
        view.layoutSubtreeIfNeeded()
        view.frame = NSRect(origin: .zero, size: view.fittingSize)
    }
}

// MARK: - The window

final class SettingsWindow: NSWindowController, NSWindowDelegate {
    unowned let bar: Controller
    let tabs = NSTabViewController()
    let accounts: AccountsPane
    let general: GeneralPane
    let about: AboutPane

    init(bar: Controller) {
        self.bar = bar
        accounts = AccountsPane(bar: bar)
        general = GeneralPane(bar: bar)
        about = AboutPane(bar: bar)
        tabs.tabStyle = .toolbar
        let panes: [(NSViewController, String, String)] = [
            (accounts, L("Accounts"), "person.2"), (general, L("General"), "gearshape"), (about, L("About"), "info.circle"),
        ]
        for (vc, title, symbol) in panes {
            vc.title = title   // the window takes its title from the pane shown; the tab's label alone leaves "Untitled"
            let item = NSTabViewItem(viewController: vc)
            item.label = title
            item.image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)
            tabs.addTabViewItem(item)
        }
        let window = NSWindow(contentViewController: tabs)
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.toolbarStyle = .preference
        window.isReleasedWhenClosed = false
        super.init(window: window)
        window.delegate = self
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    /// Show the window, on the Accounts pane with that account selected when a folder is given.
    func show(select folder: String? = nil) {
        installEditMenu()
        if let f = folder {
            tabs.selectedTabViewItemIndex = 0
            accounts.selected = f
        }
        reload()
        if window?.isVisible != true { window?.center() }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    func reload() {
        accounts.reload()
        general.reload()
    }

    /// The app has no menu bar of its own, so ⌘C, ⌘V, ⌘A and ⌘W would do nothing in this window without these.
    func installEditMenu() {
        guard NSApp.mainMenu == nil else { return }
        let main = NSMenu()
        let appItem = NSMenuItem(); main.addItem(appItem)
        let appMenu = NSMenu(); appItem.submenu = appMenu
        appMenu.addItem(withTitle: L("Close Window"), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        let editItem = NSMenuItem(); main.addItem(editItem)
        let edit = NSMenu(title: L("Edit")); editItem.submenu = edit
        edit.addItem(withTitle: L("Undo"), action: Selector(("undo:")), keyEquivalent: "z")
        edit.addItem(withTitle: L("Cut"), action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: L("Copy"), action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: L("Paste"), action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: L("Select All"), action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        NSApp.mainMenu = main
    }
}

// MARK: - Accounts

final class AccountsPane: NSViewController, NSTableViewDataSource, NSTableViewDelegate, NSTextFieldDelegate,
                          NSMenuItemValidation {
    unowned let bar: Controller
    let table = NSTableView()
    let detail = NSStackView()
    let addRemove = NSSegmentedControl()
    var selected: String?           // the selected account's folder, which a rename does not change
    var working: String?            // "Renaming…" while a command runs for the selected account
    var shownSignature = ""         // what the detail shows, so a refresh rebuilds it only when something changed
    var listSignature = ""          // what the list shows, likewise
    var nameField: NSTextField?
    var renameButton: NSButton?
    var colorTimer: Timer?
    let warnBox = checkbox(aroundPicker(L("Warn me at \(pickerMark) of its 5-hour or weekly limit")).before)
    let warnPick = NSPopUpButton()
    let pauseBox = checkbox(aroundPicker(L("Hard limit at \(pickerMark) pauses its Claude Code sessions")).before)
    let pausePick = NSPopUpButton()
    let resumeBox = checkbox(L("Resume them when usage is below the limit again"))
    var lastOutput = ""     // what the script printed the last time run() ran it

    init(bar: Controller) {
        self.bar = bar
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    var rows: [Account] { bar.snap.accounts }
    var current: Account? { rows.first { $0.folder == selected } }
    var defaultFolder: String { NSHomeDirectory() + "/Library/Application Support/Claude" }

    override func loadView() {
        let root = NSView(frame: NSRect(x: 0, y: 0, width: paneWidth, height: 520))
        preferredContentSize = root.frame.size
        for (pick, choices) in [(warnPick, AccountLimits.warnChoices), (pausePick, AccountLimits.pauseChoices)] {
            for c in choices { pick.addItem(withTitle: "\(c)%"); pick.lastItem?.tag = c }
        }
        for c in [warnBox, warnPick, pauseBox, pausePick, resumeBox] as [NSControl] {
            c.target = self
            c.action = #selector(limitsChanged)
        }

        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("account"))
        column.width = 176
        table.addTableColumn(column)
        table.headerView = nil
        table.rowHeight = 46
        table.style = .inset
        table.dataSource = self
        table.delegate = self
        // Drag an account up or down to change its place in the menu; the row's menu does the same with a click.
        table.registerForDraggedTypes([accountRowType])
        table.setDraggingSourceOperationMask(.move, forLocal: true)
        table.draggingDestinationFeedbackStyle = .gap
        table.toolTip = L("Drag an account up or down to change its place in the menu")
        let rowMenu = NSMenu()
        for (title, sel) in [(L("Move Up"), #selector(moveAccountUp)), (L("Move Down"), #selector(moveAccountDown))] {
            rowMenu.addItem(withTitle: title, action: sel, keyEquivalent: "").target = self
        }
        table.menu = rowMenu
        let scroll = NSScrollView()
        scroll.documentView = table
        scroll.hasVerticalScroller = true
        scroll.borderType = .bezelBorder

        addRemove.segmentCount = 2
        addRemove.setImage(NSImage(named: NSImage.addTemplateName), forSegment: 0)
        addRemove.setImage(NSImage(named: NSImage.removeTemplateName), forSegment: 1)
        addRemove.setToolTip(L("Add an account"), forSegment: 0)
        addRemove.setToolTip(L("Remove the selected account"), forSegment: 1)
        addRemove.trackingMode = .momentary
        addRemove.segmentStyle = .smallSquare
        addRemove.target = self
        addRemove.action = #selector(addOrRemove(_:))

        detail.orientation = .vertical
        detail.alignment = .leading
        detail.spacing = 6

        // The detail scrolls when an account has more to show than fits, rather than making the window taller.
        let page = FlippedView()
        let pageScroll = NSScrollView()
        pageScroll.drawsBackground = false
        pageScroll.hasVerticalScroller = true
        pageScroll.autohidesScrollers = true
        pageScroll.documentView = page
        for v in [scroll, addRemove, pageScroll, page, detail] as [NSView] {
            v.translatesAutoresizingMaskIntoConstraints = false
        }
        for v in [scroll, addRemove, pageScroll] as [NSView] { root.addSubview(v) }
        page.addSubview(detail)
        NSLayoutConstraint.activate([
            scroll.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 20),
            scroll.topAnchor.constraint(equalTo: root.topAnchor, constant: 20),
            scroll.widthAnchor.constraint(equalToConstant: 190),
            scroll.bottomAnchor.constraint(equalTo: addRemove.topAnchor, constant: -1),
            addRemove.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            addRemove.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -20),
            pageScroll.leadingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: 4),
            pageScroll.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            pageScroll.topAnchor.constraint(equalTo: root.topAnchor),
            pageScroll.bottomAnchor.constraint(equalTo: root.bottomAnchor),
            page.leadingAnchor.constraint(equalTo: pageScroll.contentView.leadingAnchor),
            page.trailingAnchor.constraint(equalTo: pageScroll.contentView.trailingAnchor),
            page.topAnchor.constraint(equalTo: pageScroll.contentView.topAnchor),
            detail.leadingAnchor.constraint(equalTo: page.leadingAnchor, constant: 18),
            detail.trailingAnchor.constraint(equalTo: page.trailingAnchor, constant: -20),
            detail.topAnchor.constraint(equalTo: page.topAnchor, constant: 18),
            detail.bottomAnchor.constraint(equalTo: page.bottomAnchor, constant: -18),
        ])
        view = root
    }

    // MARK: order

    func tableView(_ tableView: NSTableView, pasteboardWriterForRow row: Int) -> NSPasteboardWriting? {
        guard row < rows.count, working == nil else { return nil }
        let item = NSPasteboardItem()
        item.setString(rows[row].folder, forType: accountRowType)
        return item
    }

    func tableView(_ tableView: NSTableView, validateDrop info: NSDraggingInfo, proposedRow row: Int,
                   proposedDropOperation op: NSTableView.DropOperation) -> NSDragOperation {
        guard (info.draggingSource as? NSTableView) === table else { return [] }
        if op == .on { tableView.setDropRow(row, dropOperation: .above) }
        return .move
    }

    func tableView(_ tableView: NSTableView, acceptDrop info: NSDraggingInfo, row: Int,
                   dropOperation op: NSTableView.DropOperation) -> Bool {
        guard let folder = info.draggingPasteboard.pasteboardItems?.first?.string(forType: accountRowType),
              let from = rows.firstIndex(where: { $0.folder == folder }) else { return false }
        move(from, to: from < row ? row - 1 : row)
        return true
    }

    func move(_ from: Int, to: Int) {
        guard rows.indices.contains(from), rows.indices.contains(to), from != to else { return }
        var order = rows.map { $0.folder }
        order.insert(order.remove(at: from), at: to)
        bar.reorder(order)
    }

    @objc func moveAccountUp() { move(table.clickedRow, to: table.clickedRow - 1) }
    @objc func moveAccountDown() { move(table.clickedRow, to: table.clickedRow + 1) }

    func validateMenuItem(_ item: NSMenuItem) -> Bool {
        let r = table.clickedRow
        switch item.action {
        case #selector(moveAccountUp): return r > 0 && r < rows.count
        case #selector(moveAccountDown): return r >= 0 && r < rows.count - 1
        default: return true
        }
    }

    // MARK: list

    func numberOfRows(in tableView: NSTableView) -> Int { rows.count }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let a = rows[row]
        let cell = NSTableCellView()
        let image = NSImageView(image: icon(of: a))
        image.imageScaling = .scaleProportionallyUpOrDown
        let name = label(a.title, weight: .medium)
        let sub = label(subtitle(a), size: NSFont.smallSystemFontSize, secondary: true)
        name.lineBreakMode = .byTruncatingTail
        sub.lineBreakMode = .byTruncatingTail
        let texts = NSStackView(views: [name, sub])
        texts.orientation = .vertical
        texts.alignment = .leading
        texts.spacing = 1
        let row = hstack([image, texts])
        row.translatesAutoresizingMaskIntoConstraints = false
        cell.addSubview(row)
        cell.textField = name
        cell.imageView = image
        NSLayoutConstraint.activate([
            image.widthAnchor.constraint(equalToConstant: 30), image.heightAnchor.constraint(equalToConstant: 30),
            row.leadingAnchor.constraint(equalTo: cell.leadingAnchor, constant: 2),
            row.trailingAnchor.constraint(lessThanOrEqualTo: cell.trailingAnchor, constant: -2),
            row.centerYAnchor.constraint(equalTo: cell.centerYAnchor),
        ])
        return cell
    }

    func tableViewSelectionDidChange(_ notification: Notification) {
        let r = table.selectedRow
        guard r >= 0, r < rows.count else { return }
        if selected != rows[r].folder {
            selected = rows[r].folder
            shownSignature = ""
            showDetail()
        }
    }

    func subtitle(_ a: Account) -> String {
        if a.state == "broken" { return L("Launcher broken") }
        if bar.signedIn[a.folder] == false { return L("Not signed in") }
        var parts = [a.isOpen ? L("Open", sense: "state") : L("Closed")]
        switch bar.codeState[a.folder] {
        case .signInAgain?: parts.append(L("Claude Code: sign in again"))
        case .approve?: parts.append(L("Claude Code: approve Claude"))
        default: break
        }
        let u = bar.shown(a)
        if let w = u.week { parts.append(L("\(w)% this week")) } else if let f = u.fiveHour { parts.append(L("\(f)% of 5 hours")) }
        return parts.joined(separator: " · ")
    }

    /// The launcher's own icon file, read fresh so that a new icon shows at once; Claude's icon when no launcher.
    func icon(of a: Account) -> NSImage {
        if !a.launcher.isEmpty {
            if let img = NSImage(contentsOfFile: a.launcher + "/Contents/Resources/icon.icns") { return img }
            return NSWorkspace.shared.icon(forFile: a.launcher)
        }
        if !bar.snap.claudePath.isEmpty { return NSWorkspace.shared.icon(forFile: bar.snap.claudePath) }
        return NSImage(named: NSImage.applicationIconName) ?? NSImage()
    }

    func reload() {
        guard isViewLoaded else { return }
        if selected == nil || current == nil { selected = rows.first?.folder; shownSignature = "" }
        // Reload the list only when it changed: a reload every refresh would cut short a drag in progress.
        let list = rows.map { [$0.folder, $0.title, subtitle($0), $0.icon, $0.colorHex, $0.launcher, $0.state]
            .joined(separator: "|") }.joined(separator: "\n")
        if list != listSignature {
            listSignature = list
            table.reloadData()
        }
        if let i = rows.firstIndex(where: { $0.folder == selected }) {
            table.selectRowIndexes(IndexSet(integer: i), byExtendingSelection: false)
        }
        addRemove.setEnabled(working == nil && !bar.snap.claudePath.isEmpty, forSegment: 0)
        addRemove.setEnabled(working == nil && current.map(canRemove) == true, forSegment: 1)
        showDetail()
    }

    // MARK: detail

    func signature(_ a: Account?) -> String {
        guard let a = a else { return "none \(working ?? "")" }
        let l = bar.usageGuard.limits(a.folder)
        return [a.name, a.state, a.launcher, a.icon, a.colorHex, "\(a.ours)", a.codeHome, subtitle(a),
                "\(bar.signedIn[a.folder] ?? true)", working ?? "", "\(l.warnAt) \(l.pauseAt) \(l.resumeOnReset)",
                "\(bar.usageGuard.pausedCount(a.folder)) \(bar.liveOn)"].joined(separator: "|")
    }

    func showDetail() {
        let sig = signature(current)
        if sig == shownSignature { return }
        // Do not pull the name out from under someone who is typing a new one.
        if let f = nameField, let editor = f.currentEditor(), view.window?.firstResponder === editor,
           f.stringValue != current?.name, working == nil { return }
        shownSignature = sig
        for v in detail.arrangedSubviews { detail.removeArrangedSubview(v); v.removeFromSuperview() }
        nameField = nil
        renameButton = nil
        guard let a = current else {
            detail.addArrangedSubview(label(L("No accounts yet"), size: 17, weight: .semibold))
            detail.addArrangedSubview(small(L("Click + to add one. A launcher “Claude NAME” is made in ~/Applications, ",
                                            "and its window opens for you to log in.")))
            return
        }
        let idle = working == nil

        // Header: icon, name, state, and what can be done right away.
        let big = NSImageView(image: icon(of: a))
        big.imageScaling = .scaleProportionallyUpOrDown
        big.widthAnchor.constraint(equalToConstant: 64).isActive = true
        big.heightAnchor.constraint(equalToConstant: 64).isActive = true
        let title = label(a.title, size: 18, weight: .semibold)
        let state = label(headerState(a), secondary: true)
        for l in [title, state] {
            l.lineBreakMode = .byTruncatingTail
            l.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        }
        // The buttons, or while a command runs what it is doing, in the same place, so nothing below moves.
        let doing: NSStackView
        if let w = working {
            let spin = NSProgressIndicator()
            spin.style = .spinning
            spin.controlSize = .small
            spin.startAnimation(nil)
            doing = hstack([spin, label(w, size: NSFont.smallSystemFontSize, secondary: true)], spacing: 6)
        } else {
            let open = button(a.isOpen ? L("Bring to Front") : L("Open"), self, #selector(openAccount))
            open.isEnabled = a.state != "broken"
            let quit = button(L("Quit"), self, #selector(quitAccount))
            quit.isEnabled = a.isOpen
            for b in [open, quit] { b.controlSize = .small }
            doing = hstack([open, quit], spacing: 6)
        }
        doing.heightAnchor.constraint(equalToConstant: 22).isActive = true
        let heads = NSStackView(views: [title, state, doing])
        heads.orientation = .vertical
        heads.alignment = .leading
        heads.spacing = 3
        heads.setCustomSpacing(6, after: state)
        let head = hstack([big, heads], spacing: 12)
        detail.addArrangedSubview(head)
        head.widthAnchor.constraint(lessThanOrEqualTo: detail.widthAnchor).isActive = true
        detail.setCustomSpacing(4, after: head)

        if bar.signedIn[a.folder] == false {
            detail.addArrangedSubview(signInBox(a))
        }
        if a.state == "broken" {
            detail.addArrangedSubview(small(L("Its launcher opens a Claude.app that is no longer there. Choose Check ",
                                            "and Repair in General to fix it.")))
        }

        if a.ours {
            addNameSection(a, idle: idle)
            addIconSection(a, idle: idle)
        } else if !a.launcher.isEmpty {
            addSection(L("Name and icon"))
            detail.addArrangedSubview(small(L("\(a.launcher.replacingOccurrences(of: NSHomeDirectory(), with: "~")) was ",
                "not made by this app. Replace it with one made here to rename it and change its icon; the account ",
                "and its sign-in stay as they are.")))
            let replace = button(L("Replace with an Editable Launcher…"), self, #selector(replaceHandMade))
            replace.isEnabled = idle && (a.folder == defaultFolder || a.folder.hasPrefix(defaultFolder + "-"))
            detail.addArrangedSubview(replace)
        } else {
            addSection(L("Launcher"))
            detail.addArrangedSubview(small(a.folder == defaultFolder ?
                L("This is the account Claude opens the normal way. Make a launcher to give it a name and an icon and to ",
                "open it while other accounts are open.") :
                L("No launcher opens this account: its launcher was removed, and its sign-in and chats were kept. Make ",
                "one to use it again.")))
            let make = button(L("Make a Launcher…"), self, #selector(makeLauncher))
            make.isEnabled = idle
            detail.addArrangedSubview(make)
        }

        addCodeSection(a, idle: idle)
        addLimitsSection(a)

        addSection(L("Sign-in and chats"))
        let path = label(a.folder.replacingOccurrences(of: NSHomeDirectory(), with: "~"), secondary: true)
        path.isSelectable = true
        path.lineBreakMode = .byTruncatingMiddle
        path.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        let reveal = button(L("Show in Finder"), self, #selector(showFolder))
        reveal.controlSize = .small
        reveal.isEnabled = FileManager.default.fileExists(atPath: a.folder)
        let where_ = hstack([path, reveal])
        detail.addArrangedSubview(where_)
        where_.widthAnchor.constraint(lessThanOrEqualTo: detail.widthAnchor).isActive = true

        if a.ours || a.launcher.isEmpty {
            let remove = button(a.ours ? L("Remove Account…") : L("Delete Account Data…"), self, #selector(removeAccount))
            remove.isEnabled = idle && canRemove(a)
            detail.setCustomSpacing(14, after: where_)
            detail.addArrangedSubview(remove)
            if !canRemove(a) {
                detail.addArrangedSubview(small(a.folder == defaultFolder ?
                    L("Claude's own account is never deleted here.") :
                    L("Only launchers made by this app are removed here.")))
            }
        }
        for v in detail.arrangedSubviews where v is NSTextField {
            v.widthAnchor.constraint(lessThanOrEqualTo: detail.widthAnchor).isActive = true
        }
    }

    /// Whether the account shares ~/.claude with the others or has a Claude Code of its own.
    func addCodeSection(_ a: Account, idle: Bool) {
        addSection(L("Claude Code"))
        let separate = !a.codeHome.isEmpty
        let box = checkbox(L("Keep sessions and setup separate from my other accounts"))
        box.state = separate ? .on : .off
        box.target = self
        box.action = #selector(separateChanged(_:))
        box.isEnabled = idle && a.ours && a.folder != defaultFolder && a.state != "broken"
        detail.addArrangedSubview(box)
        let note: String
        if a.folder == defaultFolder {
            note = L("Claude's own account always uses the shared ~/.claude. To keep accounts apart, turn this on for the ",
                "others.")
        } else if separate {
            note = L("Its sessions, memory, skills, CLAUDE.md, settings and MCP servers are its own, in ",
                "\(a.codeHome.replacingOccurrences(of: NSHomeDirectory(), with: "~")). Sessions in other accounts ",
                "no longer list or message its sessions.")
        } else {
            note = L("Off: it shares ~/.claude with your other accounts, so their sessions can list and message each other.") +
                (a.ours ? "" : L(" This needs a launcher made here."))
        }
        detail.addArrangedSubview(small(note))
    }

    /// Ask, quit the account if it is open (Claude reads the folder only when it starts), switch, and open it again.
    @objc func separateChanged(_ sender: NSButton) {
        guard let a = current, a.ours, working == nil else { return }
        let on = sender.state == .on
        let ask = NSAlert()
        let quits = a.isOpen ? L(" \(a.title) quits and opens again, which stops its running Claude Code sessions.") : ""
        let copy = checkbox(L("Start with a copy of my skills, CLAUDE.md, memory, settings and MCP servers"))
        copy.state = .on
        if on {
            ask.messageText = L("Give \(a.title) its own Claude Code?")
            ask.informativeText = L("From then on its sessions, memory and setup are separate: a change in one account no ",
                "longer reaches the other, and sessions cannot message across. Its own sessions come along; the ",
                "originals stay in ~/.claude.") + quits
            if !FileManager.default.fileExists(atPath: a.codeHome) && !hadCodeHome(a) {
                copy.sizeToFit()
                ask.accessoryView = copy
            }
        } else {
            ask.messageText = L("Share Claude Code with your other accounts again?")
            ask.informativeText = L("\(a.title) goes back to ~/.claude, and its sessions are copied there, where your ",
                "other accounts can see them. Its own skills, memory and settings stay in ",
                "\(a.codeHome.replacingOccurrences(of: NSHomeDirectory(), with: "~")), unused.") + quits
        }
        ask.addButton(withTitle: on ? L("Make Separate") : L("Share Again"))
        ask.addButton(withTitle: L("Cancel"))
        let go: (NSApplication.ModalResponse) -> Void = { [weak self] r in
            guard let self = self else { return }
            guard r == .alertFirstButtonReturn else {
                self.shownSignature = ""
                self.showDetail()   // back to how it is
                return
            }
            let args = on ? ["separate", a.name] + (copy.state == .on ? [] : ["--empty"]) : ["share", a.name]
            self.switchCode(a, args)
        }
        if let w = view.window { ask.beginSheetModal(for: w, completionHandler: go) } else { go(ask.runModal()) }
    }

    /// The account had a Claude Code of its own before; separate brings that back instead of making a new copy.
    func hadCodeHome(_ a: Account) -> Bool {
        let home = NSHomeDirectory()
        let mine = (a.folder as NSString).lastPathComponent
        let names = (try? FileManager.default.contentsOfDirectory(atPath: home)) ?? []
        return names.contains { n in
            guard n.hasPrefix(".claude-"),
                  let note = try? String(contentsOfFile: "\(home)/\(n)/.claude-multi-desktop", encoding: .utf8)
            else { return false }
            return note.components(separatedBy: "\n").first == mine
        }
    }

    func switchCode(_ a: Account, _ args: [String]) {
        working = a.isOpen ? L("Quitting \(a.title)…") : L("Switching…")
        shownSignature = ""
        reload()
        // The app would otherwise take the quit for one that Claude did by itself, for an update.
        bar.seenOpen[a.folder] = nil
        DispatchQueue.global().async { [weak self] in
            let closed = quitAndWait(a.pids, seconds: 20)
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.working = nil
                guard closed else {
                    self.shownSignature = ""
                    self.reload()
                    self.sheet(L("\(a.title) did not quit"), L("Close its window (answer it if it asks about unsaved work), ",
                               "then try again. Nothing was changed."))
                    return
                }
                self.run(L("Switching the Claude Code of \(a.title)…"), args) { ok in
                    if a.isOpen { self.bar.open(a) }
                    let note = self.lastOutput.components(separatedBy: "\n").first { $0.hasPrefix("note: ") }
                    if ok, let n = note { self.sheet(L("Another launcher opens this account"), String(n.dropFirst(6))) }
                }
            }
        }
    }

    /// A warning at a share of the 5-hour or weekly limit, and a hard limit that pauses the account's Claude Code
    /// sessions. Both are off until turned on.
    func addLimitsSection(_ a: Account) {
        addSection(L("Usage limits"))
        let l = bar.usageGuard.limits(a.folder)
        warnBox.state = l.warnAt > 0 ? .on : .off
        warnPick.selectItem(withTag: l.warnAt > 0 ? l.warnAt : AccountLimits.defaultWarn)
        warnPick.isEnabled = l.warnAt > 0
        pauseBox.state = l.pauseAt > 0 ? .on : .off
        pausePick.selectItem(withTag: l.pauseAt > 0 ? l.pauseAt : AccountLimits.defaultPause)
        pausePick.isEnabled = l.pauseAt > 0
        resumeBox.state = l.resumeOnReset ? .on : .off
        resumeBox.isEnabled = l.pauseAt > 0
        let indent = NSView()
        indent.widthAnchor.constraint(equalToConstant: 18).isActive = true
        detail.addArrangedSubview(hstack([warnBox, warnPick, label(aroundPicker(L("Warn me at \(pickerMark) of its 5-hour or weekly limit")).after)], spacing: 6))
        detail.addArrangedSubview(hstack([pauseBox, pausePick, label(aroundPicker(L("Hard limit at \(pickerMark) pauses its Claude Code sessions")).after)],
                                         spacing: 6))
        detail.addArrangedSubview(hstack([indent, resumeBox], spacing: 0))
        pauseBox.toolTip = L("A paused session sends no more requests until you resume it from the menu. One that ",
            "starts while usage is over the limit is paused too.")
        var note = L("Both are off until you turn them on. A paused session sends no more requests until you resume it ",
            "from the menu.")
        if !bar.liveOn {
            note += L(" Live usage is off, so these go by what Claude last recorded, which can be hours old.")
        }
        detail.addArrangedSubview(small(note))
        if !bar.liveOn && (l.warnAt > 0 || l.pauseAt > 0) {
            let on = button(L("Turn On Live Usage"), self, #selector(turnOnLive))
            on.controlSize = .small
            detail.addArrangedSubview(on)
        }
        let n = bar.usageGuard.pausedCount(a.folder)
        if n > 0 {
            let resume = button(L("Resume Now"), self, #selector(resumeNow))
            resume.controlSize = .small
            detail.addArrangedSubview(hstack([label(n == 1 ? L("1 Claude Code session is paused.") :
                                                    L("\(n) Claude Code sessions are paused."), weight: .medium), resume]))
        }
    }

    @objc func limitsChanged() {
        guard let a = current else { return }
        let l = AccountLimits(warnAt: warnBox.state == .on ? warnPick.selectedTag() : 0,
                              pauseAt: pauseBox.state == .on ? pausePick.selectedTag() : 0,
                              resumeOnReset: pauseBox.state == .on && resumeBox.state == .on)
        bar.usageGuard.set(l, for: a.folder)
        bar.redraw()
    }

    @objc func turnOnLive() {
        bar.liveOn = true
        bar.live.retryKeychain()
        bar.refreshLive()
        bar.redraw()
    }

    @objc func resumeNow() {
        guard let a = current else { return }
        bar.usageGuard.resumeByUser(a)
    }

    func headerState(_ a: Account) -> String {
        var parts = [a.state == "broken" ? L("Launcher broken") : a.isOpen ? L("Open", sense: "state") : L("Closed")]
        parts.append(bar.signedIn[a.folder] == false ? L("not signed in") : L("signed in"))
        if let note = bar.codeState[a.folder]?.menuNote { parts.append(note) }
        let u = bar.shown(a)
        if let f = u.fiveHour { parts.append(L("5-hour \(f)%")) }
        if let w = u.week { parts.append(L("week \(w)%")) }
        return parts.joined(separator: " · ")
    }

    /// A section's title, with more room above it than between the lines of a section.
    func addSection(_ text: String) {
        if let last = detail.arrangedSubviews.last { detail.setCustomSpacing(14, after: last) }
        detail.addArrangedSubview(sectionTitle(text))
    }

    func sectionTitle(_ text: String) -> NSTextField {
        let l = label(text, size: NSFont.smallSystemFontSize, weight: .semibold, secondary: true)
        let spaced = NSMutableAttributedString(string: text.uppercased(), attributes: [
            .font: NSFont.systemFont(ofSize: NSFont.smallSystemFontSize - 1, weight: .semibold),
            .foregroundColor: NSColor.secondaryLabelColor, .kern: 0.6,
        ])
        l.attributedStringValue = spaced
        return l
    }

    func signInBox(_ a: Account) -> NSView {
        let box = NSBox()
        box.boxType = .custom
        box.cornerRadius = 8
        box.borderColor = NSColor.separatorColor
        box.fillColor = NSColor.controlAccentColor.withAlphaComponent(0.08)
        box.contentViewMargins = NSSize(width: 10, height: 8)
        let envelope = NSImageView(image: NSImage(systemSymbolName: "envelope", accessibilityDescription: L("Email")) ??
                                   NSImage())
        envelope.contentTintColor = .controlAccentColor
        let text = label(signInFirst, size: NSFont.smallSystemFontSize, wraps: true)
        let row = NSStackView(views: [envelope, text])
        row.orientation = .horizontal
        row.alignment = .top
        row.spacing = 8
        box.contentView = row
        return box
    }

    func addNameSection(_ a: Account, idle: Bool) {
        addSection(L("Name"))
        let field = NSTextField(string: a.name)
        field.delegate = self
        field.target = self
        field.action = #selector(rename)
        field.isEnabled = idle
        field.widthAnchor.constraint(equalToConstant: 200).isActive = true
        let go = button(L("Rename"), self, #selector(rename))
        go.isEnabled = false
        let tip = L("The launcher in ~/Applications is renamed; its sign-in and chats stay.")
        field.toolTip = tip
        go.toolTip = tip
        nameField = field
        renameButton = go
        detail.addArrangedSubview(hstack([label("Claude", secondary: true), field, go]))
    }

    func controlTextDidChange(_ obj: Notification) {
        guard let f = nameField, let a = current else { return }
        let new = f.stringValue.trimmingCharacters(in: .whitespaces)
        renameButton?.isEnabled = working == nil && !new.isEmpty && new != a.name
    }

    func addIconSection(_ a: Account, idle: Bool) {
        addSection(L("Icon"))
        let style = NSSegmentedControl(labels: [L("Letter"), "Claude", L("Picture…")], trackingMode: .selectOne,
                                       target: self, action: #selector(pickStyle(_:)))
        style.selectedSegment = ["letter": 0, "claude": 1, "image": 2][a.icon] ?? 0
        style.isEnabled = idle
        detail.addArrangedSubview(style)
        var swatches: [NSView] = []
        let colorsOn = idle && a.icon != "image"
        for h in launcherPalette {
            let s = Swatch(hex: h, target: self, action: #selector(pickSwatch(_:)))
            s.chosen = h == a.colorHex.uppercased()
            s.isEnabled = colorsOn
            swatches.append(s)
        }
        let well = NSColorWell()
        well.color = a.color
        well.target = self
        well.action = #selector(pickWell(_:))
        well.isEnabled = colorsOn
        well.toolTip = L("Any colour")
        well.widthAnchor.constraint(equalToConstant: 38).isActive = true
        well.heightAnchor.constraint(equalToConstant: 22).isActive = true
        detail.addArrangedSubview(hstack(swatches + [well], spacing: 2))
        detail.addArrangedSubview(small(a.icon == "image" ? L("A picture keeps its own colours.") :
                                        L("If the Dock keeps the old icon, drag the launcher out of the Dock and back.")))
    }

    // MARK: actions

    func canRemove(_ a: Account) -> Bool {
        if a.ours { return true }
        return a.launcher.isEmpty && a.folder != defaultFolder
    }

    /// Run the script for the selected account in the background, then refresh; a failure is shown in a sheet.
    func run(_ doing: String, _ args: [String], then: ((Bool) -> Void)? = nil) {
        working = doing
        shownSignature = ""
        reload()
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }
            let r = self.bar.tool.run(args)
            DispatchQueue.main.async {
                self.working = nil
                self.lastOutput = r.output
                self.shownSignature = ""
                self.listSignature = ""     // the command may have drawn a new icon: read the files again
                if r.status != 0 {
                    let lines = r.output.components(separatedBy: "\n").filter { !$0.isEmpty }.suffix(4)
                    self.sheet(L("That did not work"), lines.joined(separator: "\n")
                        .replacingOccurrences(of: "claude-multi-desktop: ", with: ""))
                }
                then?(r.status == 0)
                self.reload()
                self.bar.refresh()
            }
        }
    }

    func sheet(_ title: String, _ text: String) {
        let a = NSAlert()
        a.messageText = title
        a.informativeText = text
        if let w = view.window, w.isVisible { a.beginSheetModal(for: w) } else { a.runModal() }
    }

    @objc func openAccount() { if let a = current { bar.openOrFront(a) } }

    @objc func quitAccount() { if let a = current { bar.quit(a) } }

    @objc func showFolder() {
        guard let a = current else { return }
        NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: a.folder)])
    }

    @objc func rename() {
        guard let a = current, a.ours, working == nil, let f = nameField else { return }
        let new = f.stringValue.trimmingCharacters(in: .whitespaces)
        guard !new.isEmpty, new != a.name else { return }
        run(L("Renaming to Claude \(new)…"), ["rename", a.name, new])
    }

    @objc func pickStyle(_ sender: NSSegmentedControl) {
        guard let a = current, a.ours, working == nil else { return }
        switch sender.selectedSegment {
        case 0 where a.icon != "letter": restyle(a, icon: "letter", ["--icon", "letter"])
        case 1 where a.icon != "claude": restyle(a, icon: "claude", ["--icon", "claude"])
        case 2:
            let panel = NSOpenPanel()
            panel.allowedContentTypes = [.image]
            panel.message = L("Choose a picture for Claude \(a.name)")
            panel.prompt = L("Use Picture")
            let done: (NSApplication.ModalResponse) -> Void = { [weak self] r in
                guard let self = self else { return }
                if r == .OK, let url = panel.url {
                    self.restyle(a, icon: "image", ["--icon", url.path])
                } else {
                    self.shownSignature = ""
                    self.showDetail()   // back to the style it has
                }
            }
            if let w = view.window { panel.beginSheetModal(for: w, completionHandler: done) } else { done(panel.runModal()) }
        default: break
        }
    }

    @objc func pickSwatch(_ sender: Swatch) {
        guard let a = current, a.ours, working == nil, sender.hex != a.colorHex.uppercased() else { return }
        restyle(a, color: sender.hex, ["--color", sender.hex])
    }

    /// Show the chosen style or colour at once, then let the script draw the icon. It takes about half a second; the
    /// window used to show the old choice until the next full refresh, seconds later.
    func restyle(_ a: Account, icon: String? = nil, color: String? = nil, _ args: [String]) {
        if let i = bar.snap.accounts.firstIndex(where: { $0.folder == a.folder }) {
            if let s = icon { bar.snap.accounts[i].icon = s }
            if let c = color { bar.snap.accounts[i].colorHex = c }
        }
        run(L("Drawing the icon…"), ["icon", a.name] + args)
    }

    /// The colour panel sends a change for every step of a drag, so wait until it rests before drawing the icon.
    @objc func pickWell(_ sender: NSColorWell) {
        colorTimer?.invalidate()
        colorTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: false) { [weak self] _ in
            guard let self = self, let a = self.current, a.ours, self.working == nil,
                  let h = hex(of: sender.color), h != a.colorHex.uppercased() else { return }
            self.restyle(a, color: h, ["--color", h])
        }
    }

    @objc func addOrRemove(_ sender: NSSegmentedControl) {
        if sender.selectedSegment == 1 { removeAccount(); return }
        let menu = NSMenu()
        let new = NSMenuItem(title: L("New Account…"), action: #selector(newAccount), keyEquivalent: "")
        new.target = self
        menu.addItem(new)
        let def = NSMenuItem(title: L("Launcher for the Account You Already Use…"), action: #selector(makeDefaultLauncher),
                             keyEquivalent: "")
        def.target = self
        def.isEnabled = rows.contains { $0.folder == defaultFolder && $0.launcher.isEmpty }
        def.toolTip = L("Claude opened the normal way uses this account. A launcher gives it a name and an icon, and ",
            "opens it while other accounts are open.")
        menu.autoenablesItems = false
        menu.addItem(def)
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: sender.bounds.height + 2), in: sender)
    }

    @objc func newAccount() { bar.addAccount() }

    /// Make a launcher of ours for an account opened by a launcher made by hand, and move that one to the Trash.
    @objc func replaceHandMade() {
        guard let a = current, !a.ours, !a.launcher.isEmpty else { return }
        let isDefault = a.folder == defaultFolder
        let name = isDefault ? a.name : String(a.folder.dropFirst(defaultFolder.count + 1))
        let ask = NSAlert()
        ask.messageText = L("Replace the launcher of \(a.title)?")
        ask.informativeText = L("A launcher “Claude \(name)” made by this app opens the same account, so its name and ",
            "icon can be changed here. \(a.launcher.replacingOccurrences(of: NSHomeDirectory(), with: "~")) goes to ",
            "the Trash. The account's sign-in and chats stay as they are.")
        ask.addButton(withTitle: L("Replace"))
        ask.addButton(withTitle: L("Cancel"))
        let old = URL(fileURLWithPath: a.launcher)
        let go: (NSApplication.ModalResponse) -> Void = { [weak self] r in
            guard r == .alertFirstButtonReturn else { return }
            self?.run(L("Making Claude \(name)…"), ["add", name] + (isDefault ? ["--default"] : [])) { ok in
                guard ok else { return }
                NSWorkspace.shared.recycle([old]) { _, error in
                    if let e = error {
                        self?.sheet(L("The old launcher is still there"), L("Move \(old.path) to the Trash yourself: ") +
                                    e.localizedDescription)
                    }
                }
            }
        }
        if let w = view.window { ask.beginSheetModal(for: w, completionHandler: go) } else { go(ask.runModal()) }
    }

    @objc func makeDefaultLauncher() {
        selected = defaultFolder
        makeLauncher()
    }

    /// A launcher for an account that has none: the account Claude opens the normal way, or one whose launcher was
    /// removed with its data kept.
    @objc func makeLauncher() {
        guard let a = current, a.launcher.isEmpty else { return }
        let isDefault = a.folder == defaultFolder
        if !isDefault {
            run(L("Making Claude \(a.name)…"), ["add", a.name])
            return
        }
        let ask = NSAlert()
        ask.messageText = L("Name the account you already use")
        ask.informativeText = L("A launcher “Claude NAME” is made in ~/Applications for the account Claude opens the ",
            "normal way. Its sign-in and chats stay as they are.")
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
        field.placeholderString = "Personal"
        ask.accessoryView = field
        ask.addButton(withTitle: L("Make Launcher"))
        ask.addButton(withTitle: L("Cancel"))
        ask.window.initialFirstResponder = field
        let go: (NSApplication.ModalResponse) -> Void = { [weak self] r in
            let name = field.stringValue.trimmingCharacters(in: .whitespaces)
            guard r == .alertFirstButtonReturn, !name.isEmpty else { return }
            self?.run(L("Making Claude \(name)…"), ["add", name, "--default"])
        }
        if let w = view.window { ask.beginSheetModal(for: w, completionHandler: go) } else { go(ask.runModal()) }
    }

    /// Remove an account: its launcher, and with the box ticked its sign-in and chats too. An open account quits first.
    @objc func removeAccount() {
        guard let a = current, canRemove(a), working == nil else { return }
        let hasLauncher = a.ours
        let mayDelete = a.folder != defaultFolder
        let ask = NSAlert()
        ask.alertStyle = .warning
        ask.messageText = hasLauncher ? L("Remove \(a.title)?") : L("Delete the sign-in and chats of \(a.title)?")
        var text = hasLauncher ? L("Its launcher is removed from ~/Applications.") :
            L("No launcher opens this account any more. This deletes its folder from this Mac.")
        if a.isOpen { text += L(" It is open now, so it quits first, as with ⌘Q.") }
        text += a.codeHome.isEmpty ? L(" Claude Code sessions stay: they are in ~/.claude, which your accounts share.") :
            L(" It has a Claude Code of its own; that is kept unless you tick the box, which deletes it as well.")
        ask.informativeText = text
        let delete = checkbox(L("Also delete its sign-in and chats on this Mac"))
        delete.state = .off
        if hasLauncher && mayDelete {
            let box = NSStackView(views: [delete, small(L("Leave this off to keep them: the account stays listed here, ",
                                                         "and a new launcher brings it back."))])
            box.orientation = .vertical
            box.alignment = .leading
            box.spacing = 4
            box.arrangedSubviews.last?.widthAnchor.constraint(equalToConstant: 300).isActive = true
            box.layoutSubtreeIfNeeded()
            box.frame = NSRect(origin: .zero, size: box.fittingSize)
            ask.accessoryView = box
        }
        ask.addButton(withTitle: hasLauncher ? L("Remove") : L("Delete"))
        ask.addButton(withTitle: L("Cancel"))
        ask.buttons[0].hasDestructiveAction = true
        let go: (NSApplication.ModalResponse) -> Void = { [weak self] r in
            guard let self = self, r == .alertFirstButtonReturn else { return }
            let wipe = !hasLauncher || delete.state == .on
            var args = ["remove", a.name]
            if wipe { args += ["--delete-data", "--yes"] }
            self.working = a.isOpen ? L("Quitting \(a.title)…") : L("Removing \(a.title)…")
            self.shownSignature = ""
            self.reload()
            DispatchQueue.global().async {
                let closed = quitAndWait(a.pids, seconds: 20)
                DispatchQueue.main.async {
                    self.working = nil
                    guard closed else {
                        self.shownSignature = ""
                        self.reload()
                        self.sheet(L("\(a.title) did not quit"), L("Close its window (answer it if it asks about unsaved ",
                                   "work), then remove it again."))
                        return
                    }
                    self.run(wipe ? L("Deleting \(a.title)…") : L("Removing \(a.title)…"), args) { ok in
                        if ok { self.selected = nil }
                    }
                }
            }
        }
        if let w = view.window { ask.beginSheetModal(for: w, completionHandler: go) } else { go(ask.runModal()) }
    }
}

/// Ask these processes to quit, as ⌘Q does, and wait until they have. True when none is left.
func quitAndWait(_ pids: [pid_t], seconds: Double) -> Bool {
    for pid in pids { kill(pid, SIGTERM) }
    let until = Date().addingTimeInterval(seconds)
    while Date() < until {
        if pids.allSatisfy({ kill($0, 0) != 0 }) { return true }
        Thread.sleep(forTimeInterval: 0.25)
    }
    return pids.allSatisfy { kill($0, 0) != 0 }
}

// MARK: - General

final class GeneralPane: NSViewController {
    unowned let bar: Controller
    let shows = NSPopUpButton()
    let shortcut = ShortcutRecorder(shortcut: Shortcut.load())
    let shortcutNote = small(L("Opens this menu from any app. Click, then press keys such as ⌃⌥C; Delete clears it."))
    let live = checkbox(L("Ask claude.ai for live usage"))
    let login = checkbox(L("Open Claude Multi Desktop Bar at login"))
    let autoCheck = checkbox(L("Check for updates automatically"))
    let autoInstall = checkbox(L("Download and install updates automatically"))
    let checkNow = NSButton(title: L("Check Now"), target: nil, action: nil)
    let updateNote = small("")
    let claude = label("", secondary: true)
    let update = NSButton(title: L("Check for Claude Updates"), target: nil, action: nil)
    let follow = checkbox(L("When Claude closes an account to update, update every account"))
    let codeWatch = checkbox(L("Tell me when Claude Code needs a new sign-in or an approval"))
    let repair = NSButton(title: L("Check and Repair"), target: nil, action: nil)
    let repairNote = small("")

    init(bar: Controller) {
        self.bar = bar
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    override func loadView() {
        let root = NSView(frame: NSRect(x: 0, y: 0, width: paneWidth, height: 600))
        shows.addItems(withTitles: BarShows.allCases.map { $0.label })
        shows.target = self
        shows.action = #selector(pickShows)
        for (b, sel) in [(live, #selector(toggleLive)), (login, #selector(toggleLogin)),
                         (autoCheck, #selector(toggleAutoCheck)), (autoInstall, #selector(toggleAutoInstall)),
                         (checkNow, #selector(checkForAppUpdate)), (follow, #selector(toggleFollow)),
                         (codeWatch, #selector(toggleCodeWatch)),
                         (update, #selector(claudeUpdate)), (repair, #selector(runRepair))] {
            b.target = self
            b.action = sel
        }
        for b in [update, repair, checkNow] { b.bezelStyle = .rounded }
        shortcut.onChange = { [weak self] s in
            Shortcut.save(s)
            if !HotKey.register(s) {
                self?.shortcutNote.stringValue = s.map { L("\($0.display) is taken by another app; try another.") }
                    ?? L("That shortcut is taken by another app; try another.")
            } else {
                self?.shortcutNote.stringValue = s == nil ? L("Opens this menu from any app. Click, then press keys ",
                    "such as ⌃⌥C; Delete clears it.") : L("Press \(s!.display) in any app to open this menu.")
            }
        }
        claude.isSelectable = true
        claude.lineBreakMode = .byTruncatingMiddle
        let width: CGFloat = 420
        let liveNote = small(L("Reads the sign-in Claude Desktop saved for each account (macOS asks once; click Always ",
            "Allow) and asks claude.ai for its usage every five minutes, every minute near a usage limit you set. ",
            "When off, the menu shows what Claude last recorded."))
        let updateInfo = small(L("Asks GitHub once a day for the newest version of this app; nothing about you or your ",
            "accounts is sent. An update must match the checksum GitHub lists for it before it replaces this app."))
        let followNote = small(L("Claude installs an update by closing an account that has sat idle, but the update ",
            "cannot go in while another account is open, and the closed account stays closed. With this on, the other ",
            "accounts close too, the update goes in, and every account opens again. Claude Code sessions in them stop ",
            "as they do on ⌘Q."))
        let codeNote = small(L("claude.ai gives Claude Code its token only while an account's sign-in is recent, and at ",
            "times wants you to approve Claude first. Claude says so only in its log. With this on, the account turns ",
            "red here and you get a notification; once you sign in again, a new Code session opens in that window so ",
            "you can approve Claude right away. Opening the session needs Accessibility access."))
        repairNote.stringValue = L("Finds launchers whose Claude.app has moved and fixes them, and lists account ",
            "folders that lost their launcher.")
        for v in [liveNote, shortcutNote, updateInfo, updateNote, followNote, codeNote, repairNote, claude] {
            v.widthAnchor.constraint(equalToConstant: width).isActive = true
            v.preferredMaxLayoutWidth = width   // so that the pane's height can be measured before it is shown
        }
        let grid = NSGridView(views: [
            [label(L("Menu bar shows:")), shows],
            [label(L("Shortcut:")), shortcut],
            [NSGridCell.emptyContentView, shortcutNote],
            [label(L("Usage:")), live],
            [NSGridCell.emptyContentView, liveNote],
            [label(L("Startup:")), login],
            [label(L("Updates:")), autoCheck],
            [NSGridCell.emptyContentView, autoInstall],
            [NSGridCell.emptyContentView, hstack([checkNow, updateNote])],
            [NSGridCell.emptyContentView, updateInfo],
            [label(L("Claude:")), claude],
            [NSGridCell.emptyContentView, update],
            [NSGridCell.emptyContentView, follow],
            [NSGridCell.emptyContentView, followNote],
            [label(L("Claude Code:")), codeWatch],
            [NSGridCell.emptyContentView, codeNote],
            [label(L("Launchers:")), repair],
            [NSGridCell.emptyContentView, repairNote],
            [label(L("Settings:")), hstack([button(L("Restore Defaults…"), self, #selector(restoreDefaults)),
                                         button(L("Uninstall…"), self, #selector(uninstall))])],
        ])
        updateNote.widthAnchor.constraint(equalToConstant: width - 110).isActive = true
        updateNote.preferredMaxLayoutWidth = width - 110
        grid.column(at: 0).xPlacement = .trailing
        grid.rowAlignment = .firstBaseline
        grid.rowSpacing = 8
        grid.columnSpacing = 10
        for r in [3, 5, 6, 10, 12, 14, 16, 18] { grid.row(at: r).topPadding = 10 }
        grid.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(grid)
        // A little left of the middle, as in English. A language with longer labels or checkboxes gets a wider pane,
        // so that nothing is cut off at either edge.
        let centred = grid.centerXAnchor.constraint(equalTo: root.centerXAnchor, constant: -30)
        centred.priority = .defaultLow
        NSLayoutConstraint.activate([
            grid.topAnchor.constraint(equalTo: root.topAnchor, constant: 24),
            grid.leadingAnchor.constraint(greaterThanOrEqualTo: root.leadingAnchor, constant: 24),
            grid.trailingAnchor.constraint(lessThanOrEqualTo: root.trailingAnchor, constant: -24),
            centred,
        ])
        view = root
        reload()
        root.setFrameSize(NSSize(width: max(paneWidth, grid.fittingSize.width + 48), height: root.frame.height))
        root.layoutSubtreeIfNeeded()
        root.setFrameSize(NSSize(width: root.frame.width, height: grid.fittingSize.height + 48))
        preferredContentSize = root.frame.size
    }

    func reload() {
        guard isViewLoaded else { return }
        shows.selectItem(at: BarShows.allCases.firstIndex(of: bar.barShows) ?? 0)
        live.state = bar.liveOn ? .on : .off
        login.state = LoginItem.isOn ? .on : .off
        let u = bar.updater
        autoCheck.state = u.autoCheck ? .on : .off
        autoInstall.state = u.autoInstall ? .on : .off
        checkNow.isEnabled = !u.checking && !u.working
        if u.checking {
            updateNote.stringValue = L("Checking…")
        } else if u.staged != nil {
            updateNote.stringValue = L("Version \(u.stagedVersion) is ready; it goes in when this app restarts.")
        } else if let r = u.available {
            updateNote.stringValue = L("Version \(r.version) is available (you have \(u.current)).")
        } else if let e = u.lastError {
            updateNote.stringValue = L("The last check failed: \(e)")
        } else if let d = u.lastCheck {
            let f = RelativeDateTimeFormatter()
            f.unitsStyle = .full
            updateNote.stringValue = L("Version \(u.current), up to date; checked \(f.localizedString(for: d, relativeTo: Date())).")
        } else {
            updateNote.stringValue = L("Version \(u.current).")
        }
        let snap = bar.snap
        claude.stringValue = snap.claudePath.isEmpty ? L("Claude.app not found") :
            L("Claude \(snap.version) at \(snap.claudePath.replacingOccurrences(of: NSHomeDirectory(), with: "~"))")
        update.title = snap.update.isEmpty ? L("Check for Claude Updates") : L("Update Claude to \(snap.update)…")
        update.isEnabled = bar.busy == nil && !snap.claudePath.isEmpty
        follow.state = bar.followClaudeUpdates ? .on : .off
        codeWatch.state = bar.watchCodeSignIn ? .on : .off
        repair.isEnabled = bar.busy == nil
    }

    @objc func pickShows() {
        bar.barShows = BarShows.allCases[max(0, shows.indexOfSelectedItem)]
    }

    @objc func toggleLive() {
        bar.liveOn = live.state == .on
        if bar.liveOn { bar.live.retryKeychain(); bar.refreshLive() }
        bar.redraw()
    }

    @objc func toggleLogin() {
        LoginItem.set(login.state == .on)
        bar.buildMenu()
    }

    @objc func toggleAutoCheck() {
        bar.updater.autoCheck = autoCheck.state == .on
        if bar.updater.autoCheck { bar.updater.checkIfDue() }
    }

    @objc func toggleAutoInstall() { bar.updater.autoInstall = autoInstall.state == .on }

    @objc func toggleFollow() { bar.followClaudeUpdates = follow.state == .on }

    @objc func toggleCodeWatch() { bar.watchCodeSignIn = codeWatch.state == .on }

    @objc func checkForAppUpdate() { bar.updater.check(userInitiated: true) }

    @objc func claudeUpdate() {
        if bar.snap.update.isEmpty { bar.checkForUpdates() } else { bar.updateClaude() }
    }

    @objc func runRepair() {
        repair.isEnabled = false
        repairNote.stringValue = L("Checking…")
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }
            let r = self.bar.tool.run(["doctor", "--fix"])
            DispatchQueue.main.async {
                self.repairNote.stringValue = r.output.trimmingCharacters(in: .whitespacesAndNewlines)
                    .replacingOccurrences(of: NSHomeDirectory(), with: "~")
                self.repair.isEnabled = true
                self.bar.refresh()
            }
        }
    }

    func confirm(_ title: String, _ text: String, _ ok: String, then: @escaping () -> Void) {
        let a = NSAlert()
        a.messageText = title
        a.informativeText = text
        a.addButton(withTitle: ok)
        a.addButton(withTitle: L("Cancel"))
        guard let w = view.window else { return }
        a.beginSheetModal(for: w) { if $0 == .alertFirstButtonReturn { then() } }
    }

    @objc func restoreDefaults() {
        confirm(L("Restore the default settings?"),
                L("What the menu bar shows, live usage, the keyboard shortcut and the update settings go back to how ",
                "they were at first. Accounts, their usage limits and Open at Login stay as they are."), L("Restore")) {
            [weak self] in
            guard let self = self else { return }
            for k in ["barShows", "liveUsage", "shortcut", "updateAutoCheck", "updateAutoInstall", "updateSkipped",
                      "updateRemindAfter", "followClaudeUpdates", "watchCodeSignIn"] { prefs.removeObject(forKey: k) }
            HotKey.register(nil)
            self.shortcut.shortcut = nil
            self.bar.redraw()
        }
    }

    @objc func uninstall() {
        confirm(L("Uninstall Claude Multi Desktop Bar?"),
                L("The app moves to the Trash, and its settings and Open at Login are removed. Your accounts, their ",
                "launchers, sign-ins and chats stay, and so does the claude-multi-desktop command. To remove an ",
                "account too, choose Remove Account… in Accounts first."), L("Uninstall")) { [weak self] in
            guard let self = self else { return }
            self.bar.usageGuard.resumeAll()
            LoginItem.set(false)
            HotKey.register(nil)
            let app = URL(fileURLWithPath: Bundle.main.bundlePath)
            NSWorkspace.shared.recycle([app]) { _, error in
                if error != nil {
                    NSWorkspace.shared.activateFileViewerSelecting([app])
                    self.bar.alert(L("Move the app to the Trash yourself"),
                                   L("macOS did not let this app move itself. Drag it from the Finder window to the Trash."))
                }
                if let id = Bundle.main.bundleIdentifier { UserDefaults.standard.removePersistentDomain(forName: id) }
                if prefs !== UserDefaults.standard, let suite = ProcessInfo.processInfo.environment["CMD_BAR_PREFS"] {
                    UserDefaults.standard.removePersistentDomain(forName: suite)
                }
                exit(0)
            }
        }
    }
}

// MARK: - About

final class AboutPane: NSViewController {
    unowned let bar: Controller
    let site = "https://jackson-cmd.github.io/claude-multi-desktop/"
    let repo = "https://github.com/jackson-cmd/claude-multi-desktop"

    init(bar: Controller) {
        self.bar = bar
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    override func loadView() {
        let root = NSView(frame: NSRect(x: 0, y: 0, width: paneWidth, height: 560))
        let icon = NSImageView(image: NSApp.applicationIconImage ?? NSImage())
        icon.widthAnchor.constraint(equalToConstant: 72).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 72).isActive = true
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        let what = label(L("Run several Claude Desktop accounts side by side on one Mac. Share one Claude Code ",
                         "setup between them, or keep an account separate with its own sessions and setup."), wraps: true)
        what.alignment = .center
        what.widthAnchor.constraint(equalToConstant: 460).isActive = true
        let features = label([
            L("•  Each account's 5-hour and weekly usage in the menu bar, live from claude.ai if you like"),
            L("•  Usage limits per account: a warning at a share you choose, or a hard limit that pauses its Claude Code sessions"),
            L("•  Switch accounts with ⌘1–⌘9, or open the menu from any app with a shortcut you set"),
            L("•  Copy a Claude Code session's name to hand its work to a session in another account"),
            L("•  Update Claude in every account at once, and this app by itself"),
            L("•  Add, rename, restyle, reorder and remove accounts here in Settings"),
        ].joined(separator: "\n"), size: NSFont.smallSystemFontSize + 1, wraps: true)
        let hang = NSMutableParagraphStyle()
        hang.headIndent = 14
        hang.paragraphSpacing = 3
        hang.tabStops = [NSTextTab(textAlignment: .left, location: 14)]
        features.attributedStringValue = NSAttributedString(
            string: features.stringValue.replacingOccurrences(of: "•  ", with: "•\t"),
            attributes: [.font: features.font!, .paragraphStyle: hang])
        features.widthAnchor.constraint(equalToConstant: 460).isActive = true
        let actions = hstack([button(L("Check for Updates…"), self, #selector(checkUpdates)),
                              button(L("Copy Diagnostic Info"), self, #selector(copyDiagnostics))])
        let links = hstack([button(L("Guide"), self, #selector(openGuide)), button(L("GitHub"), self, #selector(openRepo)),
                            button(L("Report a Problem"), self, #selector(openIssue))])
        let fine = small(L("Unofficial; not affiliated with Anthropic. MIT License. For accounts you are entitled to ",
                         "use; not a way around usage limits."))
        fine.alignment = .center
        fine.widthAnchor.constraint(equalToConstant: 460).isActive = true
        let stack = NSStackView(views: [icon, label("Claude Multi Desktop Bar", size: 18, weight: .semibold),
                                        label(version.map { L("Version \($0)") } ?? L("Development build"), secondary: true),
                                        what, features, actions, links, fine])
        stack.orientation = .vertical
        stack.alignment = .centerX
        stack.spacing = 10
        stack.setCustomSpacing(14, after: what)
        stack.setCustomSpacing(18, after: features)
        stack.setCustomSpacing(18, after: links)
        stack.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            stack.topAnchor.constraint(equalTo: root.topAnchor, constant: 30),
        ])
        view = root
        for l in [what, features, fine] { l.preferredMaxLayoutWidth = 460 }
        root.layoutSubtreeIfNeeded()
        root.setFrameSize(NSSize(width: paneWidth, height: stack.fittingSize.height + 60))
        preferredContentSize = root.frame.size
    }

    @objc func checkUpdates() { bar.updater.check(userInitiated: true) }

    @objc func copyDiagnostics() {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(bar.diagnostics(), forType: .string)
        bar.showFlash(L("Diagnostic info copied"))
    }

    @objc func openGuide() { NSWorkspace.shared.open(URL(string: site)!) }
    @objc func openRepo() { NSWorkspace.shared.open(URL(string: repo)!) }
    @objc func openIssue() {
        copyDiagnostics()
        bar.showFlash(L("Diagnostic info copied: paste it into the report"), seconds: 8)
        NSWorkspace.shared.open(URL(string: repo + "/issues/new/choose")!)
    }
}

// MARK: - For tests: print or draw the window without showing it

/// Prints what each pane shows, one account at a time, then returns: for tests, and for a look without a screen.
func printSettings(_ c: Controller) {
    let w = SettingsWindow(bar: c)
    func dump(_ v: NSView, _ indent: String) {
        if v.isHidden { return }
        var line: String?
        switch v {
        case let s as Swatch: line = (s.chosen ? "(●" : "(") + s.hex + ")" + (s.isEnabled ? "" : " (disabled)")
        case let p as NSPopUpButton: line = "<\(p.titleOfSelectedItem ?? "")>"
        case let b as NSButton:
            let isBox = b.identifier == checkboxID
            line = (isBox ? (b.state == .on ? "[x] " : "[ ] ") + b.title : "[\(b.title)]") +
                (b.isEnabled ? "" : " (disabled)")
        case let s as NSSegmentedControl:
            line = (0..<s.segmentCount).map { i -> String in
                let t = s.label(forSegment: i) ?? (i == 0 ? "+" : "-")
                return s.selectedSegment == i && s.trackingMode == .selectOne ? "*\(t)*" : t
            }.joined(separator: " | ") + (s.isEnabled ? "" : " (disabled)")
        case let t as NSTextField where !t.stringValue.isEmpty:
            line = t.isEditable ? "{\(t.stringValue)}" : t.stringValue
        case is NSColorWell: line = "(colour well)"
        default: break
        }
        if let l = line { print(indent + l.replacingOccurrences(of: "\n", with: "\n" + indent)) }
        if v is NSControl && !(v is NSTextField) { return }
        for s in v.subviews { dump(s, indent) }
    }
    _ = w.general.view
    _ = w.about.view
    _ = w.accounts.view
    for i in w.tabs.tabViewItems.indices.reversed() { w.tabs.selectedTabViewItemIndex = i }
    print("window: \(w.window?.title ?? "")")
    print("== Accounts")
    for a in c.snap.accounts {
        w.accounts.selected = a.folder
        w.accounts.shownSignature = ""
        w.accounts.reload()
        print("-- \(a.title)  [list: \(w.accounts.subtitle(a))]")
        dump(w.accounts.detail, "  ")
    }
    print("-- + / -")
    dump(w.accounts.addRemove, "  ")
    print("== General")
    dump(w.general.view, "  ")
    print("== About")
    dump(w.about.view, "  ")
}

/// Draws each pane (each account on its own) to PNG files in a folder: for a look at the window without a screen.
func renderSettings(_ c: Controller, into folder: String) {
    NSApp.appearance = NSAppearance(named: .aqua)
    let w = SettingsWindow(bar: c)
    try? FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: true)
    func draw(_ v: NSView, _ name: String) {
        let holder = NSWindow(contentRect: v.frame, styleMask: [.titled], backing: .buffered, defer: false)
        holder.contentView = v
        v.layoutSubtreeIfNeeded()
        guard let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds) else { return }
        v.cacheDisplay(in: v.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: folder + "/" + name))
        print(folder + "/" + name)
    }
    for (i, a) in c.snap.accounts.enumerated() {
        w.accounts.selected = a.folder
        w.accounts.shownSignature = ""
        _ = w.accounts.view
        w.accounts.reload()
        draw(w.accounts.view, "accounts-\(i + 1).png")
    }
    w.general.reload()
    draw(w.general.view, "general.png")
    let form = AddAccountForm(othersOpen: true)
    form.view.frame.size.width += 40
    draw(form.view, "add-account.png")
    draw(w.about.view, "about.png")
}
