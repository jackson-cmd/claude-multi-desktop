// Live usage: each account's usage from claude.ai, asked with that account's own sign-in, the same request Claude's
// usage settings make. The app itself never reads a sign-in: the usage helper (usage-helper/main.swift, inside the app
// as Contents/Helpers/Claude Multi Desktop Bar Usage) does, and prints only the percentages. It reads the key Claude
// keeps in the login keychain as "Claude Safe Storage", which macOS lets it do once you allow it; as the helper stays
// the same from one release to the next, that is asked once, not after every update. Off until turned on.
import Foundation
import SQLite3

struct Limit {
    let key: String         // five_hour, seven_day, seven_day_opus, ...
    let percent: Int
    let resets: Date?
}

struct LiveResult {
    var limits: [Limit] = []
    var fetched = Date()
    var problem: String?
    var noLimits = false    // claude.ai answered but reported no usage limits for this account

    func limit(_ key: String) -> Limit? { limits.first { $0.key == key } }
    var fiveHour: Limit? { limit("five_hour") }
    var week: Limit? { limit("seven_day") }
}

final class LiveUsage {
    private(set) var keyProblem: String?
    private var results: [String: LiveResult] = [:]    // by account folder
    private var running = false
    private let lock = NSLock()
    private(set) var lastRun: Date?

    func result(_ folder: String) -> LiveResult? {
        lock.lock(); defer { lock.unlock() }
        return results[folder]
    }

    /// Forget a refusal so that the next refresh asks the keychain again (after the user chooses Refresh).
    func retryKeychain() { lock.lock(); keyProblem = nil; lock.unlock() }

    /// The usage helper inside the app (see usage-helper/main.swift); CMD_BAR_USAGE_HELPER points elsewhere in tests.
    static var helperPath: String? {
        if let p = ProcessInfo.processInfo.environment["CMD_BAR_USAGE_HELPER"], !p.isEmpty { return p }
        let p = Bundle.main.bundlePath + "/Contents/Helpers/Claude Multi Desktop Bar Usage"
        return FileManager.default.isExecutableFile(atPath: p) ? p : nil
    }

    /// Fetch usage for these account folders by running the usage helper, which alone reads the sign-ins. Runs on a
    /// background queue and waits while macOS shows the keychain prompt; one run at a time.
    func refresh(folders: [String], appVersion: String) {
        lock.lock()
        if running { lock.unlock(); return }
        lastRun = Date()
        if let p = keyProblem {    // refused or missing: do not ask again on every refresh
            for f in folders { results[f] = LiveResult(problem: p) }
            lock.unlock(); return
        }
        running = true
        lock.unlock()
        let lines = runHelper(folders: folders, appVersion: appVersion)
        lock.lock(); defer { running = false; lock.unlock() }
        guard let lines = lines else {
            for f in folders { results[f] = LiveResult(problem: L("the usage helper is missing; reinstall the app")) }
            return
        }
        var seen = Set<String>()
        for line in lines {
            guard let d = (try? JSONSerialization.jsonObject(with: Data(line.utf8))) as? [String: Any],
                  let folder = d["folder"] as? String, folders.contains(folder) else { continue }
            seen.insert(folder)
            if let p = d["problem"] as? String {
                results[folder] = LiveResult(problem: p)
                if d["keychain"] as? Bool == true { keyProblem = p }
                continue
            }
            let limits = (d["limits"] as? [[String: Any]] ?? []).compactMap { l -> Limit? in
                guard let k = l["key"] as? String, let pc = l["percent"] as? Int else { return nil }
                return Limit(key: k, percent: pc, resets: (l["resets"] as? Double).map { Date(timeIntervalSince1970: $0) })
            }
            results[folder] = LiveResult(limits: limits.sorted { $0.key < $1.key }, fetched: Date(), problem: nil,
                                         noLimits: limits.isEmpty)
        }
        for f in folders where !seen.contains(f) { results[f] = LiveResult(problem: L("no answer from the usage helper")) }
    }

    private func runHelper(folders: [String], appVersion: String) -> [String]? {
        guard let path = Self.helperPath else { return nil }
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        p.arguments = [appVersion] + folders
        let out = Pipe()
        p.standardOutput = out
        p.standardError = FileHandle.nullDevice
        do { try p.run() } catch { return nil }
        let data = out.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return String(decoding: data, as: UTF8.self).split(separator: "\n").map(String.init)
    }

    // MARK: whether an account is signed in

    /// Whether Claude has saved a sign-in for this account folder. Reads only whether the cookie is there, not its
    /// value, so it needs no keychain access.
    static func isSignedIn(folder: String) -> Bool {
        let path = folder + "/Cookies"
        guard FileManager.default.fileExists(atPath: path),
              let encoded = path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else { return false }
        var db: OpaquePointer?
        guard sqlite3_open_v2("file:\(encoded)?immutable=1", &db, SQLITE_OPEN_READONLY | SQLITE_OPEN_URI, nil) == SQLITE_OK
        else { sqlite3_close(db); return false }
        defer { sqlite3_close(db) }
        var st: OpaquePointer?
        defer { sqlite3_finalize(st) }
        let sql = """
            SELECT 1 FROM cookies WHERE name = 'sessionKey' AND host_key IN ('.claude.ai', 'claude.ai')
            AND (length(encrypted_value) > 0 OR length(value) > 0) LIMIT 1
            """
        return sqlite3_prepare_v2(db, sql, -1, &st, nil) == SQLITE_OK && sqlite3_step(st) == SQLITE_ROW
    }
}
