import SwiftUI
import Combine

struct ModFile: Identifiable {
    let id = UUID()
    let url: URL
    var name: String { url.lastPathComponent }
    var sizeString: String {
        guard let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize else { return "?" }
        return ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file)
    }
}

struct MergeResult {
    let totalFiles: Int
    let conflicts: Int
    let outputURL: URL
    var sizeString: String {
        let size = (try? outputURL.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        return ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file)
    }
}

@MainActor
class MergeViewModel: ObservableObject {
    @Published var selectedFiles: [ModFile] = []
    @Published var isMerging = false
    @Published var progress: Double = 0
    @Published var progressMessage: String = ""
    @Published var mergeResult: MergeResult? = nil
    @Published var errorMessage: String? = nil

    // Shared result URL for overwrite tab
    static var pendingOverwriteURL: URL?

    func addFiles(_ urls: [URL]) {
        let existing = Set(selectedFiles.map { $0.url.lastPathComponent })
        for url in urls {
            guard url.startAccessingSecurityScopedResource() else { continue }
            if !existing.contains(url.lastPathComponent) {
                selectedFiles.append(ModFile(url: url))
            }
        }
    }

    func removeFile(_ file: ModFile) {
        selectedFiles.removeAll { $0.id == file.id }
    }

    func startMerge(serverURL: String) async {
        guard selectedFiles.count >= 2 else { return }
        isMerging = true
        mergeResult = nil
        errorMessage = nil
        progress = 0

        do {
            // Phase 1: create upload session
            progressMessage = "Đang khởi tạo phiên gộp..."
            progress = 0.05
            let uploadID = try await createUploadSession(serverURL: serverURL)

            // Phase 2: upload files in chunks
            for (i, file) in selectedFiles.enumerated() {
                progressMessage = "Đang tải lên (\(i+1)/\(selectedFiles.count)): \(file.name)"
                progress = 0.1 + Double(i) / Double(selectedFiles.count) * 0.5
                try await uploadZip(file: file, uploadID: uploadID, serverURL: serverURL)
            }

            // Phase 3: merge
            progressMessage = "Máy chủ đang xử lý gộp thông minh..."
            progress = 0.7
            let result = try await requestMerge(uploadID: uploadID, serverURL: serverURL)

            // Phase 4: download result
            progressMessage = "Đang tải gói đã gộp..."
            progress = 0.85
            let outputURL = try await downloadResult(mergeID: result.mergeID, serverURL: serverURL)

            progress = 1.0
            progressMessage = "Hoàn tất!"
            mergeResult = MergeResult(
                totalFiles: result.totalFiles,
                conflicts: result.conflicts,
                outputURL: outputURL
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isMerging = false
    }

    func shareResult() {
        guard let url = mergeResult?.outputURL else { return }
        let av = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.rootViewController?
            .present(av, animated: true)
    }

    func sendToOverwrite() {
        MergeViewModel.pendingOverwriteURL = mergeResult?.outputURL
        NotificationCenter.default.post(name: .switchToOverwrite, object: nil)
    }

    // MARK: - Network

    private func createUploadSession(serverURL: String) async throws -> String {
        let url = URL(string: "\(serverURL)/api/upload/new")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let json = try JSONDecoder().decode([String: String].self, from: data)
        return json["upload_id"] ?? UUID().uuidString
    }

    private func uploadZip(file: ModFile, uploadID: String, serverURL: String) async throws {
        let url = URL(string: "\(serverURL)/api/upload/\(uploadID)/file")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        let boundary = UUID().uuidString
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(file.name)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: application/zip\r\n\r\n".data(using: .utf8)!)
        body.append(try Data(contentsOf: file.url))
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        req.httpBody = body

        _ = try await URLSession.shared.data(for: req)
    }

    private struct MergeResponse: Decodable {
        let mergeID: String
        let totalFiles: Int
        let conflicts: Int
        enum CodingKeys: String, CodingKey {
            case mergeID = "merge_id"
            case totalFiles = "total_files"
            case conflicts
        }
    }

    private func requestMerge(uploadID: String, serverURL: String) async throws -> MergeResponse {
        let url = URL(string: "\(serverURL)/api/upload/\(uploadID)/aov-merge")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        let (data, _) = try await URLSession.shared.data(for: req)
        return try JSONDecoder().decode(MergeResponse.self, from: data)
    }

    private func downloadResult(mergeID: String, serverURL: String) async throws -> URL {
        let url = URL(string: "\(serverURL)/api/merge/\(mergeID)/download")!
        let (localURL, _) = try await URLSession.shared.download(from: url)
        let dest = FileManager.default.temporaryDirectory
            .appendingPathComponent("AKI_Merged_\(Date().timeIntervalSince1970).zip")
        try? FileManager.default.removeItem(at: dest)
        try FileManager.default.moveItem(at: localURL, to: dest)
        return dest
    }
}

extension Notification.Name {
    static let switchToOverwrite = Notification.Name("switchToOverwrite")
}
