import SwiftUI

enum ConvertDirection { case zipToPatch, patchToZip }

@MainActor
class PatchViewModel: ObservableObject {
    @Published var direction: ConvertDirection = .zipToPatch
    @Published var sourceFile: ModFile? = nil
    @Published var sourcePassword: String = ""
    @Published var outputName: String = ""
    @Published var outputPassword: String = ""
    @Published var isConverting = false
    @Published var progress: Double = 0
    @Published var progressMessage: String = ""
    @Published var conversionResult: URL? = nil
    @Published var errorMessage: String? = nil

    func convert(serverURL: String) async {
        guard let file = sourceFile else { return }
        isConverting = true
        conversionResult = nil
        errorMessage = nil
        progress = 0

        do {
            progressMessage = "Đang tải file lên máy chủ..."
            progress = 0.2
            let uploadID = try await uploadFile(file: file, serverURL: serverURL)

            progressMessage = "Đang chuyển đổi..."
            progress = 0.6

            let endpoint = direction == .zipToPatch ? "zip-to-patch" : "patch-to-zip"
            let resultURL = try await requestConvert(
                uploadID: uploadID,
                endpoint: endpoint,
                sourcePassword: sourcePassword,
                outputName: outputName,
                outputPassword: outputPassword,
                serverURL: serverURL
            )

            progressMessage = "Đang tải kết quả về..."
            progress = 0.85
            let localURL = try await downloadResult(from: resultURL)
            progress = 1.0
            conversionResult = localURL
        } catch {
            errorMessage = error.localizedDescription
        }
        isConverting = false
    }

    func shareResult(url: URL) {
        let av = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.rootViewController?
            .present(av, animated: true)
    }

    private func uploadFile(file: ModFile, serverURL: String) async throws -> String {
        let newURL = URL(string: "\(serverURL)/api/upload/new")!
        let (data, _) = try await URLSession.shared.data(from: newURL)
        let json = try JSONDecoder().decode([String: String].self, from: data)
        let uploadID = json["upload_id"] ?? UUID().uuidString

        let uploadURL = URL(string: "\(serverURL)/api/upload/\(uploadID)/file")!
        var req = URLRequest(url: uploadURL)
        req.httpMethod = "POST"
        let boundary = UUID().uuidString
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        var body = Data()
        body.append("--\(boundary)\r\nContent-Disposition: form-data; name=\"file\"; filename=\"\(file.name)\"\r\nContent-Type: application/octet-stream\r\n\r\n".data(using: .utf8)!)
        body.append(try Data(contentsOf: file.url))
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        req.httpBody = body
        _ = try await URLSession.shared.data(for: req)
        return uploadID
    }

    private func requestConvert(uploadID: String, endpoint: String, sourcePassword: String, outputName: String, outputPassword: String, serverURL: String) async throws -> String {
        let url = URL(string: "\(serverURL)/api/upload/\(uploadID)/\(endpoint)")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let payload: [String: String] = [
            "source_password": sourcePassword,
            "output_name": outputName.isEmpty ? "output" : outputName,
            "output_password": outputPassword
        ]
        req.httpBody = try JSONEncoder().encode(payload)
        let (data, _) = try await URLSession.shared.data(for: req)
        let json = try JSONDecoder().decode([String: String].self, from: data)
        return json["download_url"] ?? ""
    }

    private func downloadResult(from urlString: String) async throws -> URL {
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        let (localURL, _) = try await URLSession.shared.download(from: url)
        let ext = direction == .zipToPatch ? "3105" : "zip"
        let dest = FileManager.default.temporaryDirectory.appendingPathComponent("AKI_\(outputName.isEmpty ? "output" : outputName).\(ext)")
        try? FileManager.default.removeItem(at: dest)
        try FileManager.default.moveItem(at: localURL, to: dest)
        return dest
    }
}
