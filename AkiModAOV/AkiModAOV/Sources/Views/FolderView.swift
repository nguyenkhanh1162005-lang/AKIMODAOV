import SwiftUI

struct FileItem: Identifiable {
    let id = UUID()
    let url: URL
    var name: String { url.lastPathComponent }
    var isDirectory: Bool { (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false }
    var size: Int { (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0 }
    var sizeString: String { isDirectory ? "" : ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file) }
    var modDate: Date { (try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? Date() }
    var icon: String {
        if isDirectory { return "folder.fill" }
        switch url.pathExtension.lowercased() {
        case "zip": return "doc.zipper"
        case "3105": return "lock.doc.fill"
        case "png", "jpg", "jpeg": return "photo.fill"
        case "txt": return "doc.text.fill"
        default: return "doc.fill"
        }
    }
    var iconColor: Color {
        if isDirectory { return AkiTheme.warning }
        switch url.pathExtension.lowercased() {
        case "zip": return AkiTheme.success
        case "3105": return AkiTheme.info
        default: return AkiTheme.textSecondary
        }
    }
}

@MainActor
class FolderViewModel: ObservableObject {
    @Published var currentPath: URL = FileManager.default.temporaryDirectory
    @Published var items: [FileItem] = []
    @Published var searchText: String = ""
    @Published var selectedItem: FileItem? = nil
    @Published var showInfo = false

    var filtered: [FileItem] {
        searchText.isEmpty ? items : items.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    let quickLocations: [(name: String, path: URL)] = {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let tmp = FileManager.default.temporaryDirectory
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        return [
            ("Documents", docs),
            ("Tạm (Tmp)", tmp),
            ("Caches", caches),
        ]
    }()

    func load(at url: URL) {
        currentPath = url
        items = (try? FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey]))?.map { FileItem(url: $0) }.sorted { a, b in
            if a.isDirectory != b.isDirectory { return a.isDirectory }
            return a.name.localizedCompare(b.name) == .orderedAscending
        } ?? []
    }

    func refresh() { load(at: currentPath) }

    func delete(_ item: FileItem) {
        try? FileManager.default.removeItem(at: item.url)
        refresh()
    }

    func share(_ item: FileItem) {
        let av = UIActivityViewController(activityItems: [item.url], applicationActivities: nil)
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first?.windows.first?.rootViewController?.present(av, animated: true)
    }
}

struct FolderView: View {
    @StateObject private var vm = FolderViewModel()
    @State private var showQuickLocations = true

    var body: some View {
        NavigationView {
            ZStack {
                AkiTheme.background.ignoresSafeArea()
                VStack(spacing: 0) {
                    PageHeader(title: "Thư Mục", subtitle: "Duyệt & quản lý file trên máy", icon: "folder.fill")
                        .padding(.bottom, 8)

                    // Search
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundColor(AkiTheme.textSecondary)
                        TextField("Tìm kiếm...", text: $vm.searchText).foregroundColor(AkiTheme.textPrimary)
                    }
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(AkiTheme.surfaceHigh)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(AkiTheme.border, lineWidth: 1))
                    .padding(.horizontal, 16).padding(.bottom, 8)

                    // Quick locations
                    if showQuickLocations {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(vm.quickLocations, id: \.name) { loc in
                                    Button(loc.name) { vm.load(at: loc.path); showQuickLocations = false }
                                        .font(.system(size: 12, weight: .semibold))
                                        .padding(.horizontal, 12).padding(.vertical, 6)
                                        .background(AkiTheme.surfaceHigh)
                                        .foregroundColor(AkiTheme.accent)
                                        .clipShape(Capsule())
                                        .overlay(Capsule().stroke(AkiTheme.border, lineWidth: 1))
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.bottom, 8)
                    }

                    // Breadcrumb
                    if !showQuickLocations {
                        HStack(spacing: 4) {
                            Button { showQuickLocations = true; vm.items = [] } label: {
                                Image(systemName: "house.fill").font(.caption).foregroundColor(AkiTheme.accent)
                            }
                            Image(systemName: "chevron.right").font(.caption2).foregroundColor(AkiTheme.textDisabled)
                            Text(vm.currentPath.lastPathComponent)
                                .font(.caption)
                                .foregroundColor(AkiTheme.textSecondary)
                                .lineLimit(1)
                            Spacer()
                            Button { vm.refresh() } label: {
                                Image(systemName: "arrow.clockwise").font(.caption).foregroundColor(AkiTheme.accent)
                            }
                        }
                        .padding(.horizontal, 16).padding(.bottom, 6)
                    }

                    // File list
                    if vm.filtered.isEmpty && !showQuickLocations {
                        Spacer()
                        VStack(spacing: 10) {
                            Image(systemName: "tray").font(.largeTitle).foregroundColor(AkiTheme.textDisabled)
                            Text("Thư mục trống").foregroundColor(AkiTheme.textSecondary)
                        }
                        Spacer()
                    } else {
                        List(vm.filtered) { item in
                            FileRowView(item: item, vm: vm)
                                .listRowBackground(AkiTheme.surfaceHigh)
                                .listRowSeparatorTint(AkiTheme.border)
                                .onTapGesture {
                                    if item.isDirectory { vm.load(at: item.url) }
                                    else { vm.share(item) }
                                }
                        }
                        .scrollContentBackground(.hidden)
                        .listStyle(.plain)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct FileRowView: View {
    let item: FileItem
    @ObservedObject var vm: FolderViewModel
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.icon)
                .font(.title3)
                .foregroundColor(item.iconColor)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AkiTheme.textPrimary)
                    .lineLimit(1)
                if !item.sizeString.isEmpty {
                    Text(item.sizeString).font(.caption2).foregroundColor(AkiTheme.textSecondary)
                }
            }
            Spacer()
            if item.isDirectory {
                Image(systemName: "chevron.right").font(.caption).foregroundColor(AkiTheme.textDisabled)
            } else {
                Menu {
                    Button("Chia sẻ / Lưu") { vm.share(item) }
                    Button("Xóa", role: .destructive) { vm.delete(item) }
                } label: {
                    Image(systemName: "ellipsis").foregroundColor(AkiTheme.textSecondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
