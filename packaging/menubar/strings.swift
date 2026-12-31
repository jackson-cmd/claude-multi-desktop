// The app's text in the user's language. Every piece of text the app shows is written in English in the code, inside
// L("…"). L looks the English up in Resources/LANG.lproj/Localizable.strings, which build.sh writes from
// packaging/menubar/i18n/LANG.json; macOS picks LANG from the languages in System Settings. Text that has no
// translation stays in English. A value put into the text with \(…) is {1}, {2}, … in the table, so that a translation
// can move it. Several pieces given to one L are one text: L("first half ", "second half").
// Unofficial; not affiliated with Anthropic. https://github.com/jackson-cmd/claude-multi-desktop  ·  MIT License
import Foundation

struct LocText: ExpressibleByStringInterpolation {
    enum Part { case text(String), value(String) }
    struct StringInterpolation: StringInterpolationProtocol {
        var parts: [Part] = []
        init(literalCapacity: Int, interpolationCount: Int) {}
        mutating func appendLiteral(_ literal: String) { parts.append(.text(literal)) }
        mutating func appendInterpolation<T>(_ value: T) { parts.append(.value("\(value)")) }
    }
    let parts: [Part]
    init(stringLiteral value: String) { parts = [.text(value)] }
    init(stringInterpolation s: StringInterpolation) { parts = s.parts }
}

enum Strings {
    /// English text → the text in the user's language. CMD_BAR_STRINGS names a table to use instead (the tests do).
    static let table: [String: String] = {
        let path = ProcessInfo.processInfo.environment["CMD_BAR_STRINGS"]
            ?? Bundle.main.path(forResource: "Localizable", ofType: "strings")
        guard let p = path, let d = NSDictionary(contentsOfFile: p) as? [String: String] else { return [:] }
        return d
    }()

    /// A file that gets every text the app asked for and the table did not have, one per line (the tests read it).
    static let missed = ProcessInfo.processInfo.environment["CMD_BAR_STRINGS_MISSED"]

    static func miss(_ key: String) {
        guard let path = missed, let line = (key.replacingOccurrences(of: "\n", with: "\\n") + "\n").data(using: .utf8) else { return }
        if let h = FileHandle(forWritingAtPath: path) {
            h.seekToEndOfFile(); h.write(line); h.closeFile()
        } else {
            FileManager.default.createFile(atPath: path, contents: line)
        }
    }

    /// text with {1}, {2}, … replaced by the values, in one pass, so that a value holding "{2}" stays as it is.
    static func fill(_ text: String, _ values: [String]) -> String {
        guard !values.isEmpty else { return text }
        var out = "", rest = Substring(text)
        while let open = rest.firstIndex(of: "{") {
            out += rest[..<open]
            let after = rest[rest.index(after: open)...]
            if let close = after.firstIndex(of: "}"), let n = Int(after[..<close]), n >= 1, n <= values.count {
                out += values[n - 1]
                rest = after[after.index(after: close)...]
            } else {
                out += "{"
                rest = after
            }
        }
        return out + rest
    }
}

func L(_ pieces: LocText...) -> String {
    var key = "", values: [String] = []
    for piece in pieces {
        for part in piece.parts {
            switch part {
            case .text(let s): key += s
            case .value(let v): values.append(v); key += "{\(values.count)}"
            }
        }
    }
    // The spaces and line breaks around a text are not translated: they join it to its neighbours.
    let core = key.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !core.isEmpty, let at = key.range(of: core) else { return Strings.fill(key, values) }
    let found = Strings.table[core]
    if found == nil { Strings.miss(core) }
    return key[..<at.lowerBound] + Strings.fill(found ?? core, values) + key[at.upperBound...]
}

/// A word that English uses for two things has a text of its own for the second one: "Open" is the button, and
/// L("Open", sense: "state") is an account that is open, "Open (state)" in the table. English shows the plain word.
func L(_ word: String, sense: String) -> String {
    let key = word + " (" + sense + ")"
    if let found = Strings.table[key] { return found }
    Strings.miss(key)
    return word
}

/// A sentence with a control in it, such as "Warn me at [80%] of its 5-hour or weekly limit". The sentence is one
/// text with a mark where the control goes, so that each language puts the control where its grammar wants it.
let pickerMark = "\u{FFFC}"

func aroundPicker(_ sentence: String) -> (before: String, after: String) {
    let parts = sentence.components(separatedBy: pickerMark)
    let trim = { (s: String) in s.trimmingCharacters(in: .whitespaces) }
    return (trim(parts[0]), parts.count > 1 ? trim(parts[1]) : "")
}
