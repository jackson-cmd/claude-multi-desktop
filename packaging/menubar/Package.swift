// swift-tools-version:5.5
// Lets `swift build` (and GitHub's CodeQL) build the menu bar app from this folder. Releases use build.sh instead,
// which builds for Apple silicon and Intel and puts the app together.
import PackageDescription

let package = Package(
    name: "ClaudeMultiDesktopBar",
    platforms: [.macOS(.v12)],
    targets: [
        .executableTarget(
            name: "ClaudeMultiDesktopBar",
            path: ".",
            exclude: ["build.sh", "usage-helper"],
            sources: ["main.swift", "live.swift", "settings.swift", "limits.swift", "updater.swift", "hotkey.swift", "signin.swift", "strings.swift"]
        ),
    ]
)
