import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var selectedTab: Int = 0
    @Published var serverURL: String = UserDefaults.standard.string(forKey: "serverURL") ?? "https://aki-aov-tools.onrender.com"
    @Published var mergeHistory: [MergeSession] = []
    @Published var patchHistory: [PatchSession] = []

    func saveServerURL(_ url: String) {
        serverURL = url
        UserDefaults.standard.set(url, forKey: "serverURL")
    }
}

struct MergeSession: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var fileCount: Int
    var conflictCount: Int
    var outputName: String
    var outputURL: URL?
}

struct PatchSession: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var direction: String
    var inputName: String
    var outputName: String
}
