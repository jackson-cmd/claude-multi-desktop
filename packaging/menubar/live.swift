// Live usage: asks claude.ai for each account's usage with that account's own sign-in, the same request Claude's
// usage settings make. Claude Desktop keeps the sign-in in the account folder's Cookies database, encrypted with a key
// that lives in the login keychain as "Claude Safe Storage"; macOS asks once before this app may read that key.
// The sign-in is kept in memory only and sent to https://claude.ai only. Off until turned on in the menu.
import CommonCrypto
import Foundation
import Security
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
    private var aesKey: Data?
    private(set) var keyProblem: String?
    private var results: [String: LiveResult] = [:]    // by account folder
    private let lock = NSLock()
    private(set) var lastRun: Date?

    func result(_ folder: String) -> LiveResult? {
        lock.lock(); defer { lock.unlock() }
        return results[folder]
    }

    /// Forget a refusal so that the next refresh asks the keychain again (after the user chooses Refresh).
    func retryKeychain() { lock.lock(); keyProblem = nil; lock.unlock() }

    /// Fetch usage for these account folders. Runs on a background queue; may show the keychain prompt once.
    func refresh(folders: [String], appVersion: String) {
        lastRun = Date()
        guard let key = key() else {
            lock.lock(); for f in folders { results[f] = LiveResult(problem: keyProblem) }; lock.unlock()
            return
        }
        for f in folders {
            let r = fetch(folder: f, key: key, appVersion: appVersion)
            lock.lock(); results[f] = r; lock.unlock()
        }
    }

    // MARK: the key Claude encrypts its cookies with

    private func key() -> Data? {
        lock.lock(); defer { lock.unlock() }
        if let k = aesKey { return k }
        if keyProblem != nil { return nil }   // refused or missing: do not ask again on every refresh
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "Claude Safe Storage",
            kSecAttrAccount as String: "Claude Key",
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var out: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &out)
        guard status == errSecSuccess, let secret = out as? Data else {
            switch status {
            case errSecItemNotFound: keyProblem = "Claude's key is not in the keychain; open Claude once"
            case errSecUserCanceled, errSecAuthFailed: keyProblem = "Keychain access was not allowed"
            default: keyProblem = "Keychain error \(status)"
            }
            return nil
        }
        // Chromium on macOS: AES-128 key = PBKDF2-HMAC-SHA1(secret, "saltysalt", 1003 rounds).
        var derived = Data(count: kCCKeySizeAES128)
        let salt = Data("saltysalt".utf8)
        let rc = derived.withUnsafeMutableBytes { d in
            salt.withUnsafeBytes { s in
                secret.withUnsafeBytes { p in
                    CCKeyDerivationPBKDF(CCPBKDFAlgorithm(kCCPBKDF2),
                                         p.baseAddress?.assumingMemoryBound(to: Int8.self), secret.count,
                                         s.baseAddress?.assumingMemoryBound(to: UInt8.self), salt.count,
                                         CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA1), 1003,
                                         d.baseAddress?.assumingMemoryBound(to: UInt8.self), kCCKeySizeAES128)
                }
            }
        }
        guard rc == kCCSuccess else { keyProblem = "Could not derive Claude's key"; return nil }
        aesKey = derived
        return derived
    }

    // MARK: the account's sign-in, from its Cookies database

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

    private func decrypt(_ blob: Data, key: Data, dbVersion: Int) -> String? {
        guard blob.count > 3, blob.prefix(3) == Data("v10".utf8) else { return nil }
        let cipher = blob.dropFirst(3)
        let iv = Data(repeating: 0x20, count: kCCBlockSizeAES128)
        var plain = Data(count: cipher.count + kCCBlockSizeAES128)
        var moved = 0
        let plainCapacity = plain.count
        let rc = plain.withUnsafeMutableBytes { o in
            cipher.withUnsafeBytes { c in
                key.withUnsafeBytes { k in
                    iv.withUnsafeBytes { v in
                        CCCrypt(CCOperation(kCCDecrypt), CCAlgorithm(kCCAlgorithmAES), CCOptions(kCCOptionPKCS7Padding),
                                k.baseAddress, key.count, v.baseAddress, c.baseAddress, cipher.count,
                                o.baseAddress, plainCapacity, &moved)
                    }
                }
            }
        }
        guard rc == kCCSuccess else { return nil }
        plain.count = moved
        // From cookie database version 24, Chromium puts a SHA-256 of the cookie's domain before the value.
        if dbVersion >= 24, plain.count >= 32 { plain = plain.dropFirst(32) }
        return String(data: plain, encoding: .utf8)
    }

    private func signIn(folder: String, key: Data) -> (session: String, org: String)? {
        let path = folder + "/Cookies"
        guard FileManager.default.fileExists(atPath: path),
              let encoded = path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else { return nil }
        var db: OpaquePointer?
        // immutable: read without taking a lock, as Claude keeps the database open while it runs.
        guard sqlite3_open_v2("file:\(encoded)?immutable=1", &db, SQLITE_OPEN_READONLY | SQLITE_OPEN_URI, nil) == SQLITE_OK
        else { sqlite3_close(db); return nil }
        defer { sqlite3_close(db) }

        var version = 0
        var st: OpaquePointer?
        if sqlite3_prepare_v2(db, "SELECT value FROM meta WHERE key = 'version'", -1, &st, nil) == SQLITE_OK,
           sqlite3_step(st) == SQLITE_ROW, let v = sqlite3_column_text(st, 0) {
            version = Int(String(cString: v)) ?? 0
        }
        sqlite3_finalize(st)

        let sql = """
            SELECT name, encrypted_value, value FROM cookies
            WHERE name IN ('sessionKey', 'lastActiveOrg') AND host_key IN ('.claude.ai', 'claude.ai')
            ORDER BY last_access_utc DESC
            """
        var found: [String: String] = [:]
        if sqlite3_prepare_v2(db, sql, -1, &st, nil) == SQLITE_OK {
            while sqlite3_step(st) == SQLITE_ROW {
                guard let n = sqlite3_column_text(st, 0) else { continue }
                let name = String(cString: n)
                if found[name] != nil { continue }
                var value: String?
                let len = Int(sqlite3_column_bytes(st, 1))
                if len > 0, let p = sqlite3_column_blob(st, 1) {
                    value = decrypt(Data(bytes: p, count: len), key: key, dbVersion: version)
                } else if let t = sqlite3_column_text(st, 2) {
                    value = String(cString: t)
                }
                if let v = value, !v.isEmpty { found[name] = v }
            }
        }
        sqlite3_finalize(st)
        guard let s = found["sessionKey"], let o = found["lastActiveOrg"] else { return nil }
        return (s, o)
    }

    // MARK: the request

    private func fetch(folder: String, key: Data, appVersion: String) -> LiveResult {
        guard let found = signIn(folder: folder, key: key) else { return LiveResult(problem: "not signed in") }
        let (session, org) = found
        guard org.range(of: "^[0-9a-fA-F-]{36}$", options: .regularExpression) != nil,
              session.allSatisfy({ $0.isASCII && !$0.isWhitespace && $0 != ";" }),
              let url = URL(string: "https://claude.ai/api/organizations/\(org)/usage") else {
            return LiveResult(problem: "unexpected sign-in data")
        }
        var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        req.httpShouldHandleCookies = false
        req.setValue("sessionKey=\(session); lastActiveOrg=\(org)", forHTTPHeaderField: "Cookie")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue("claude-multi-desktop/\(appVersion)", forHTTPHeaderField: "User-Agent")

        var result = LiveResult(problem: "no answer from claude.ai")
        let done = DispatchSemaphore(value: 0)
        let config = URLSessionConfiguration.ephemeral
        config.httpCookieStorage = nil
        config.urlCache = nil
        let http = URLSession(configuration: config)
        http.dataTask(with: req) { data, response, error in
            defer { done.signal() }
            if let error = error { result.problem = error.localizedDescription; return }
            let code = (response as? HTTPURLResponse)?.statusCode ?? 0
            guard code == 200, let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                result.problem = code == 401 || code == 403 ? "claude.ai said no (\(code)); sign in again in Claude"
                                                            : "claude.ai answered \(code)"
                return
            }
            let iso = ISO8601DateFormatter()
            iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            let isoPlain = ISO8601DateFormatter()
            var limits: [Limit] = []
            for (k, v) in json {
                guard let d = v as? [String: Any], let u = d["utilization"] as? NSNumber else { continue }
                let resets = (d["resets_at"] as? String).flatMap { iso.date(from: $0) ?? isoPlain.date(from: $0) }
                limits.append(Limit(key: k, percent: Int(u.doubleValue.rounded()), resets: resets))
            }
            result = LiveResult(limits: limits.sorted { $0.key < $1.key }, fetched: Date(), problem: nil,
                                noLimits: limits.isEmpty)
        }.resume()
        _ = done.wait(timeout: .now() + 25)
        http.finishTasksAndInvalidate()
        return result
    }
}
