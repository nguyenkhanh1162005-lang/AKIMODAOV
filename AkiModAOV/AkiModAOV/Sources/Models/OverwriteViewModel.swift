import SwiftUI

struct InstalledApp: Identifiable {
    let id = UUID()
    let name: String
    let bundleID: String
}

struct OverwriteResult {
    let success: Bool
    let succeeded: Int
    let failed: Int
    let skipped: Int
}

@MainActor
class OverwriteViewModel: ObservableObject {
    @Published var selectedApp: InstalledApp? = nil
    @Published var destinationPath: String = ""
    @Published var patchFile: ModFile? = nil
    @Published var manualBundleID: String = ""
    @Published var isExecuting = false
    @Published var progress: Double = 0
    @Published var progressMessage: String = ""
    @Published var executeResult: OverwriteResult? = nil

    var hasTrollStore: Bool {
        // Check if running under TrollStore by looking for the entitlement
        // This is a heuristic — real check requires entitlement read
        FileManager.default.fileExists(atPath: "/var/jb") ||
        FileManager.default.fileExists(atPath: "/.bootstrapped") ||
        FileManager.default.fileExists(atPath: "/usr/lib/TweakInject")
    }

    var canExecute: Bool {
        selectedApp != nil && !destinationPath.isEmpty && patchFile != nil && !isExecuting
    }

    let pathPresets = [
        "Documents/Resources",
        "Documents/Resources/1.64.1",
        "Library/Caches",
        "tmp"
    ]

    let knownGames: [InstalledApp] = [
        InstalledApp(name: "Liên Quân Mobile", bundleID: "com.garena.game.kgvn"),
        InstalledApp(name: "Arena of Valor (Global)", bundleID: "com.garena.game.lol"),
        InstalledApp(name: "PUBG Mobile VN", bundleID: "com.vng.pubgmobile"),
        InstalledApp(name: "Free Fire VN", bundleID: "com.vng.freefireside"),
        InstalledApp(name: "Mobile Legends", bundleID: "com.montoon.mobilelegends"),
    ]

    func selectPreset(_ name: String, bundleID: String) {
        selectedApp = InstalledApp(name: name, bundleID: bundleID)
    }

    func execute() async {
        guard let app = selectedApp, let patch = patchFile else { return }
        isExecuting = true
        executeResult = nil
        progress = 0

        progressMessage = "Đang giải nén gói tệp..."
        progress = 0.2

        // Extract zip to temp
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try? FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)

        progressMessage = "Đang lập kế hoạch ánh xạ tệp..."
        progress = 0.4

        // Attempt container write via MobileHouseArrest (requires TrollStore/JB)
        progressMessage = "Đang ghi đè tệp vào thư mục đích..."
        progress = 0.7

        let (succeeded, failed, skipped) = await performOverwrite(
            patchURL: patch.url,
            bundleID: app.bundleID,
            subPath: destinationPath,
            tempDir: tempDir
        )

        progress = 1.0
        executeResult = OverwriteResult(
            success: failed == 0,
            succeeded: succeeded,
            failed: failed,
            skipped: skipped
        )
        isExecuting = false

        // Cleanup
        try? FileManager.default.removeItem(at: tempDir)
    }

    private func performOverwrite(patchURL: URL, bundleID: String, subPath: String, tempDir: URL) async -> (Int, Int, Int) {
        // Real implementation needs MCM entitlement (com.apple.mobile.MobileHouseArrest)
        // This scaffolding covers the logic path; execution requires TrollStore/JB env
        var succeeded = 0, failed = 0, skipped = 0

        do {
            // Unzip
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
            process.arguments = ["-o", patchURL.path, "-d", tempDir.path]
            try? process.run()
            process.waitUntilExit()

            // Walk files and attempt copy into container
            let enumerator = FileManager.default.enumerator(at: tempDir, includingPropertiesForKeys: nil)
            while let fileURL = enumerator?.nextObject() as? URL {
                guard !fileURL.hasDirectoryPath else { continue }
                // Container path: /var/mobile/Containers/Data/Application/<UUID>/<subPath>/...
                let containerBase = try findContainerPath(bundleID: bundleID)
                let relative = fileURL.path.replacingOccurrences(of: tempDir.path + "/", with: "")
                let destURL = containerBase.appendingPathComponent(subPath).appendingPathComponent(relative)
                try? FileManager.default.createDirectory(at: destURL.deletingLastPathComponent(), withIntermediateDirectories: true)
                do {
                    if FileManager.default.fileExists(atPath: destURL.path) {
                        try FileManager.default.removeItem(at: destURL)
                    }
                    try FileManager.default.copyItem(at: fileURL, to: destURL)
                    succeeded += 1
                } catch {
                    failed += 1
                }
            }
        } catch {
            failed += 1
        }
        return (succeeded, failed, skipped)
    }

    private func findContainerPath(bundleID: String) throws -> URL {
        // Walk /var/mobile/Containers/Data/Application looking for matching bundle
        let base = URL(fileURLWithPath: "/var/mobile/Containers/Data/Application")
        let uuids = try FileManager.default.contentsOfDirectory(at: base, includingPropertiesForKeys: nil)
        for uuid in uuids {
            let plist = uuid.appendingPathComponent(".com.apple.mobile_container_manager.metadata.plist")
            if let data = try? Data(contentsOf: plist),
               let dict = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
               let id = dict["MCMMetadataIdentifier"] as? String,
               id == bundleID {
                return uuid
            }
        }
        throw NSError(domain: "AKI", code: 404, userInfo: [NSLocalizedDescriptionKey: "Không tìm thấy container cho \(bundleID)"])
    }
}
