import SwiftUI

struct ModItem: Identifiable, Decodable {
    let id: String
    let name: String
    let hero: String
    let category: String
    let size: Int
    let downloadURL: String
    let thumbnailURL: String?
    let version: String
    var sizeString: String { ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file) }
}

@MainActor
class ModStoreViewModel: ObservableObject {
    @Published var mods: [ModItem] = []
    @Published var isLoading = false
    @Published var searchText = ""
    @Published var selectedCategory = "Tất cả"
    @Published var downloadingIDs: Set<String> = []
    @Published var cachedIDs: Set<String> = []
    @Published var downloadedURLs: [String: URL] = [:]

    let categories = ["Tất cả", "Skin", "Combo", "Nút & Hạ"]
    let catalogURL = "https://raw.githubusercontent.com/nguyenkhanh1162005-lang/Aki-AOV-Tools/main/docs/mod-catalog.json"

    var filtered: [ModItem] {
        mods.filter { mod in
            (selectedCategory == "Tất cả" || mod.category == selectedCategory) &&
            (searchText.isEmpty || mod.name.localizedCaseInsensitiveContains(searchText) || mod.hero.localizedCaseInsensitiveContains(searchText))
        }
    }

    func loadCatalog() async {
        isLoading = true
        defer { isLoading = false }
        guard let url = URL(string: catalogURL),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let items = try? JSONDecoder().decode([ModItem].self, from: data) else {
            // Fallback sample data if no catalog yet
            mods = sampleMods
            return
        }
        mods = items
    }

    func download(_ mod: ModItem) async {
        guard let url = URL(string: mod.downloadURL) else { return }
        downloadingIDs.insert(mod.id)
        defer { downloadingIDs.remove(mod.id) }
        guard let (localURL, _) = try? await URLSession.shared.download(from: url) else { return }
        let dest = FileManager.default.temporaryDirectory.appendingPathComponent("\(mod.id).zip")
        try? FileManager.default.removeItem(at: dest)
        try? FileManager.default.moveItem(at: localURL, to: dest)
        cachedIDs.insert(mod.id)
        downloadedURLs[mod.id] = dest
    }

    func sendToMerge(_ mod: ModItem) {
        // Set URL for merge tab to pick up
        guard let url = downloadedURLs[mod.id] else { return }
        NotificationCenter.default.post(name: .addToMerge, object: url)
    }

    func sendToOverwrite(_ mod: ModItem) {
        guard let url = downloadedURLs[mod.id] else { return }
        MergeViewModel.pendingOverwriteURL = url
        NotificationCenter.default.post(name: .switchToOverwrite, object: nil)
    }

    private var sampleMods: [ModItem] = [
        ModItem(id: "sample1", name: "Skin Quillen Bóng Tối", hero: "Quillen", category: "Skin", size: 45_000_000, downloadURL: "", thumbnailURL: nil, version: "1.64.1"),
        ModItem(id: "sample2", name: "Combo Mod 10 Tướng", hero: "Multi", category: "Combo", size: 120_000_000, downloadURL: "", thumbnailURL: nil, version: "1.64.1"),
        ModItem(id: "sample3", name: "Nút Bấm HD + Hạ Gục", hero: "UI", category: "Nút & Hạ", size: 8_000_000, downloadURL: "", thumbnailURL: nil, version: "1.64.1"),
    ]
}

extension Notification.Name {
    static let addToMerge = Notification.Name("addToMerge")
}

struct ModStoreView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = ModStoreViewModel()

    var body: some View {
        NavigationView {
            ZStack {
                AkiTheme.background.ignoresSafeArea()
                VStack(spacing: 0) {
                    PageHeader(
                        title: "Kho Mod Skin",
                        subtitle: "Tải trực tiếp • Cài đặt 1 chạm",
                        icon: "square.grid.2x2"
                    )
                    .padding(.bottom, 8)

                    // Search + filter
                    VStack(spacing: 10) {
                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass").foregroundColor(AkiTheme.textSecondary)
                            TextField("Tìm tên tướng, skin, #ID...", text: $vm.searchText)
                                .foregroundColor(AkiTheme.textPrimary)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 10)
                        .background(AkiTheme.surfaceHigh)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(AkiTheme.border, lineWidth: 1))
                        .padding(.horizontal, 16)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(vm.categories, id: \.self) { cat in
                                    Button(cat) { vm.selectedCategory = cat }
                                        .font(.system(size: 12, weight: .bold))
                                        .padding(.horizontal, 14).padding(.vertical, 7)
                                        .background(vm.selectedCategory == cat ? AkiTheme.accentGradient : AkiTheme.surfaceHigh.eraseToAnyView())
                                        .foregroundColor(vm.selectedCategory == cat ? AkiTheme.background : AkiTheme.textSecondary)
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.bottom, 10)

                    if vm.isLoading {
                        Spacer()
                        ProgressView("Đang tải danh sách...").foregroundColor(AkiTheme.textSecondary)
                        Spacer()
                    } else if vm.filtered.isEmpty {
                        Spacer()
                        VStack(spacing: 10) {
                            Image(systemName: "tray").font(.largeTitle).foregroundColor(AkiTheme.textDisabled)
                            Text("Không có mod phù hợp").foregroundColor(AkiTheme.textSecondary)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 10) {
                                ForEach(vm.filtered) { mod in
                                    ModCard(mod: mod, vm: vm)
                                }
                                .padding(.horizontal, 16)
                            }
                            .padding(.top, 4).padding(.bottom, 32)
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { Task { await vm.loadCatalog() } } label: {
                        Image(systemName: "arrow.clockwise").foregroundColor(AkiTheme.accent)
                    }
                }
            }
        }
        .task { await vm.loadCatalog() }
    }
}

struct ModCard: View {
    let mod: ModItem
    @ObservedObject var vm: ModStoreViewModel
    @State private var showActions = false

    var isCached: Bool { vm.cachedIDs.contains(mod.id) }
    var isDownloading: Bool { vm.downloadingIDs.contains(mod.id) }

    var body: some View {
        AkiCard {
            HStack(spacing: 12) {
                // Thumbnail
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(AkiTheme.accentGlow)
                        .frame(width: 56, height: 56)
                    Image(systemName: "person.fill")
                        .font(.title2)
                        .foregroundColor(AkiTheme.accent)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(mod.name)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(AkiTheme.textPrimary)
                        .lineLimit(1)
                    HStack(spacing: 6) {
                        AkiBadge(text: mod.category, color: AkiTheme.accent)
                        Text(mod.sizeString).font(.caption2).foregroundColor(AkiTheme.textSecondary)
                        Text("v\(mod.version)").font(.caption2).foregroundColor(AkiTheme.textSecondary)
                    }
                    if isCached {
                        AkiBadge(text: "Đã lưu • 0 lượt", color: AkiTheme.success)
                    }
                }

                Spacer()

                // Action button
                if isDownloading {
                    ProgressView().progressViewStyle(CircularProgressViewStyle(tint: AkiTheme.accent)).scaleEffect(0.8)
                } else if isCached {
                    Menu {
                        Button("Đè file ngay") { vm.sendToOverwrite(mod) }
                        Button("Đưa sang Gộp file") { vm.sendToMerge(mod) }
                        Button("Lưu / Chia sẻ .zip") {
                            if let url = vm.downloadedURLs[mod.id] {
                                let av = UIActivityViewController(activityItems: [url], applicationActivities: nil)
                                UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first?.windows.first?.rootViewController?.present(av, animated: true)
                            }
                        }
                        Button("Xóa bản lưu", role: .destructive) {
                            vm.cachedIDs.remove(mod.id)
                            if let url = vm.downloadedURLs[mod.id] { try? FileManager.default.removeItem(at: url) }
                            vm.downloadedURLs.removeValue(forKey: mod.id)
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle.fill")
                            .font(.title3)
                            .foregroundColor(AkiTheme.accent)
                    }
                } else {
                    Button {
                        Task { await vm.download(mod) }
                    } label: {
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.title3)
                            .foregroundColor(AkiTheme.accent)
                    }
                    .disabled(mod.downloadURL.isEmpty)
                }
            }
            .padding(14)
        }
    }
}
