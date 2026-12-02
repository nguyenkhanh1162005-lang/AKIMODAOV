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
        FileManager.default.fileExists(atPath: "/var/jb") ||
        FileManager.default.fileExists(atPath: "/.bootstrapped") ||
        FileManager.default.fileExists(atPath: "/usr/lib/TweakInject")
    }

    var canExecute: Bool { selectedApp != nil && !destinationPath.isEmpty && patchFile != nil && !isExecuting }

    let pathPresets = ["Documents/Resources", "Documents/Resources/1.64.1", "Library/Caches", "tmp"]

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
        isExecuting = true; executeResult = nil; progress = 0
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try? FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        progressMessage = "Đang giải nén..."; progress = 0.2
        progressMessage = "Đang ánh xạ file..."; progress = 0.4
        progressMessage = "Đang ghi đè..."; progress = 0.7
        let (succeeded, failed, skipped) = await performOverwrite(patchURL: patch.url, bundleID: app.bundleID, subPath: destinationPath, tempDir: tempDir)
        progress = 1.0
        executeResult = OverwriteResult(success: failed == 0, succeeded: succeeded, failed: failed, skipped: skipped)
        isExecuting = false
        try? FileManager.default.removeItem(at: tempDir)
    }

    private func performOverwrite(patchURL: URL, bundleID: String, subPath: String, tempDir: URL) async -> (Int, Int, Int) {
        var succeeded = 0, failed = 0, skipped = 0
        do {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
            process.arguments = ["-o", patchURL.path, "-d", tempDir.path]
            try? process.run(); process.waitUntilExit()
            let enumerator = FileManager.default.enumerator(at: tempDir, includingPropertiesForKeys: nil)
            while let fileURL = enumerator?.nextObject() as? URL {
                guard !fileURL.hasDirectoryPath else { continue }
                let containerBase = try findContainerPath(bundleID: bundleID)
                let relative = fileURL.path.replacingOccurrences(of: tempDir.path + "/", with: "")
                let destURL = containerBase.appendingPathComponent(subPath).appendingPathComponent(relative)
                try? FileManager.default.createDirectory(at: destURL.deletingLastPathComponent(), withIntermediateDirectories: true)
                do {
                    if FileManager.default.fileExists(atPath: destURL.path) { try FileManager.default.removeItem(at: destURL) }
                    try FileManager.default.copyItem(at: fileURL, to: destURL)
                    succeeded += 1
                } catch { failed += 1 }
            }
        } catch { failed += 1 }
        return (succeeded, failed, skipped)
    }

    private func findContainerPath(bundleID: String) throws -> URL {
        let base = URL(fileURLWithPath: "/var/mobile/Containers/Data/Application")
        let uuids = try FileManager.default.contentsOfDirectory(at: base, includingPropertiesForKeys: nil)
        for uuid in uuids {
            let plist = uuid.appendingPathComponent(".com.apple.mobile_container_manager.metadata.plist")
            if let data = try? Data(contentsOf: plist),
               let dict = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
               let id = dict["MCMMetadataIdentifier"] as? String, id == bundleID { return uuid }
        }
        throw NSError(domain: "AKI", code: 404, userInfo: [NSLocalizedDescriptionKey: "Không tìm thấy container cho \(bundleID)"])
    }
}
