// The usage helper: the only part of Claude Multi Desktop Bar that reads a sign-in. For each account folder given, it
// decrypts the account's claude.ai sign-in from the folder's Cookies database, asks claude.ai for that account's usage
// (the request Claude's usage settings make) and prints one JSON line per folder with the percentages, or a problem.
// It never prints, stores or sends the sign-in anywhere but https://claude.ai.
//
// Why a separate program: Claude Desktop encrypts its cookies with a key it keeps in the login keychain as "Claude Safe
// Storage", and macOS lets another program read that key only after you allow it. macOS remembers the allowed program
// by a hash of its code. This helper does not change from one release of the app to the next (its built copy is kept
// in the repository, see build.sh), so you allow it once instead of after every update.
//
// Usage: usage-helper APP_VERSION FOLDER...
// Prints for each folder: {"folder":"…","limits":[{"key":"five_hour","percent":18,"resets":1765000000}]}
//                     or: {"folder":"…","problem":"…"} ("keychain":true when the keychain key could not be read)
import CommonCrypto
import Foundation
import Security
import SQLite3

func emit(_ object: [String: Any]) {
    if let data = try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys]) {
        FileHandle.standardOutput.write(data + Data("\n".utf8))
    }
}

func openCookies(_ folder: String) -> OpaquePointer? {
    let path = folder + "/Cookies"
    guard FileManager.default.fileExists(atPath: path),
          let encoded = path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else { return nil }
    var db: OpaquePointer?
    // immutable: read without taking a lock, as Claude keeps the database open while it runs.
    guard sqlite3_open_v2("file:\(encoded)?immutable=1", &db, SQLITE_OPEN_READONLY | SQLITE_OPEN_URI, nil) == SQLITE_OK
    else { sqlite3_close(db); return nil }
    return db
}

/// Whether Claude saved a sign-in in this folder, read without the keychain, so that an account that is not signed in
/// never leads to a keychain prompt.
func hasSignIn(_ folder: String) -> Bool {
    guard let db = openCookies(folder) else { return false }
    defer { sqlite3_close(db) }
    var st: OpaquePointer?
    defer { sqlite3_finalize(st) }
    let sql = """
        SELECT 1 FROM cookies WHERE name = 'sessionKey' AND host_key IN ('.claude.ai', 'claude.ai')
        AND (length(encrypted_value) > 0 OR length(value) > 0) LIMIT 1
        """
    return sqlite3_prepare_v2(db, sql, -1, &st, nil) == SQLITE_OK && sqlite3_step(st) == SQLITE_ROW
}

/// The AES key Claude encrypts its cookies with, or the reason it could not be read.
func cookieKey() -> (Data?, String?) {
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
        case errSecItemNotFound: return (nil, "Claude's key is not in the keychain; open Claude once")
        case errSecUserCanceled, errSecAuthFailed: return (nil, "Keychain access was not allowed")
        default: return (nil, "Keychain error \(status)")
        }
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
    return rc == kCCSuccess ? (derived, nil) : (nil, "Could not derive Claude's key")
}

func decrypt(_ blob: Data, key: Data, dbVersion: Int) -> String? {
    guard blob.count > 3, blob.prefix(3) == Data("v10".utf8) else { return nil }
    let cipher = blob.dropFirst(3)
    let iv = Data(repeating: 0x20, count: kCCBlockSizeAES128)
    var plain = Data(count: cipher.count + kCCBlockSizeAES128)
    var moved = 0
    let capacity = plain.count
    let rc = plain.withUnsafeMutableBytes { o in
        cipher.withUnsafeBytes { c in
            key.withUnsafeBytes { k in
                iv.withUnsafeBytes { v in
                    CCCrypt(CCOperation(kCCDecrypt), CCAlgorithm(kCCAlgorithmAES), CCOptions(kCCOptionPKCS7Padding),
                            k.baseAddress, key.count, v.baseAddress, c.baseAddress, cipher.count,
                            o.baseAddress, capacity, &moved)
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

func signIn(_ folder: String, key: Data) -> (session: String, org: String)? {
    guard let db = openCookies(folder) else { return nil }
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

func usage(_ folder: String, key: Data, appVersion: String) -> [String: Any] {
    guard let (session, org) = signIn(folder, key: key) else { return ["folder": folder, "problem": "not signed in"] }
    guard org.range(of: "^[0-9a-fA-F-]{36}$", options: .regularExpression) != nil,
          session.allSatisfy({ $0.isASCII && !$0.isWhitespace && $0 != ";" }),
          let url = URL(string: "https://claude.ai/api/organizations/\(org)/usage") else {
        return ["folder": folder, "problem": "unexpected sign-in data"]
    }
    var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
    req.httpShouldHandleCookies = false
    req.setValue("sessionKey=\(session); lastActiveOrg=\(org)", forHTTPHeaderField: "Cookie")
    req.setValue("application/json", forHTTPHeaderField: "Accept")
    req.setValue("claude-multi-desktop/\(appVersion)", forHTTPHeaderField: "User-Agent")
    var result: [String: Any] = ["folder": folder, "problem": "no answer from claude.ai"]
    let done = DispatchSemaphore(value: 0)
    let config = URLSessionConfiguration.ephemeral
    config.httpCookieStorage = nil
    config.urlCache = nil
    let http = URLSession(configuration: config)
    http.dataTask(with: req) { data, response, error in
        defer { done.signal() }
        if let error = error { result["problem"] = error.localizedDescription; return }
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard code == 200, let data = data,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            result["problem"] = code == 401 || code == 403 ? "claude.ai said no (\(code)); sign in again in Claude"
                                                           : "claude.ai answered \(code)"
            return
        }
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let isoPlain = ISO8601DateFormatter()
        var limits: [[String: Any]] = []
        for (k, v) in json.sorted(by: { $0.key < $1.key }) {
            guard let d = v as? [String: Any], let u = d["utilization"] as? NSNumber else { continue }
            var limit: [String: Any] = ["key": k, "percent": Int(u.doubleValue.rounded())]
            if let s = d["resets_at"] as? String, let t = iso.date(from: s) ?? isoPlain.date(from: s) {
                limit["resets"] = Int(t.timeIntervalSince1970)
            }
            limits.append(limit)
        }
        result = ["folder": folder, "limits": limits]
    }.resume()
    _ = done.wait(timeout: .now() + 25)
    http.finishTasksAndInvalidate()
    return result
}

let args = Array(CommandLine.arguments.dropFirst())
guard let first = args.first else {
    FileHandle.standardError.write(Data("usage: usage-helper APP_VERSION FOLDER...\n".utf8))
    exit(2)
}
let appVersion = first.count <= 20 && first.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "." || $0 == "-") })
    ? first : "unknown"
let folders = Array(args.dropFirst().prefix(64))
let signedIn = folders.filter(hasSignIn)
var key: Data?
var keyProblem: String?
if !signedIn.isEmpty { (key, keyProblem) = cookieKey() }
for folder in folders {
    if !signedIn.contains(folder) { emit(["folder": folder, "problem": "not signed in"]); continue }
    guard let k = key else { emit(["folder": folder, "problem": keyProblem ?? "no key", "keychain": true]); continue }
    emit(usage(folder, key: k, appVersion: appVersion))
}
