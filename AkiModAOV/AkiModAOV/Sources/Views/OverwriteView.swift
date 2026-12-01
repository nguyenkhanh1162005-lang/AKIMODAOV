import SwiftUI
import UniformTypeIdentifiers

struct OverwriteView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = OverwriteViewModel()
    @State private var showFilePicker = false
    @State private var showAppPicker = false

    var body: some View {
        NavigationView {
            ZStack {
                AkiTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        PageHeader(
                            title: "Đè File",
                            subtitle: "Ghi đè tài nguyên vào container ứng dụng",
                            icon: "arrow.down.to.line.compact"
                        )

                        // TrollStore notice
                        if !vm.hasTrollStore {
                            TrollStoreNotice()
                                .padding(.horizontal, 16)
                        }

                        // Step 1 - App target
                        AkiCard {
                            VStack(alignment: .leading, spacing: 12) {
                                AkiSectionHeader(title: "1. ỨNG DỤNG MỤC TIÊU", icon: "app.badge")
                                    .padding(.horizontal, 14).padding(.top, 14)

                                if let app = vm.selectedApp {
                                    HStack(spacing: 12) {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(AkiTheme.accentGlow)
                                            .frame(width: 42, height: 42)
                                            .overlay(Image(systemName: "gamecontroller.fill")
                                                .foregroundColor(AkiTheme.accent))
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(app.name).font(.system(size: 14, weight: .semibold)).foregroundColor(AkiTheme.textPrimary)
                                            Text(app.bundleID).font(.caption2).foregroundColor(AkiTheme.textSecondary)
                                        }
                                        Spacer()
                                        Button("Đổi") { showAppPicker = true }
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundColor(AkiTheme.accent)
                                    }
                                    .padding(.horizontal, 14).padding(.bottom, 14)
                                } else {
                                    AkiButton("Chọn ứng dụng đã cài", icon: "magnifyingglass", style: .ghost) {
                                        showAppPicker = true
                                    }
                                    .padding(.horizontal, 14).padding(.bottom, 14)

                                    // Quick preset
                                    HStack {
                                        Text("Chọn nhanh:").font(.caption).foregroundColor(AkiTheme.textSecondary)
                                        Button("Liên Quân") {
                                            vm.selectPreset("Liên Quân Mobile", bundleID: "com.garena.game.kgvn")
                                        }
                                        .font(.caption)
                                        .padding(.horizontal, 8).padding(.vertical, 4)
                                        .background(AkiTheme.accentGlow)
                                        .foregroundColor(AkiTheme.accent)
                                        .clipShape(Capsule())
                                    }
                                    .padding(.horizontal, 14).padding(.bottom, 14)
                                }
                            }
                        }
                        .padding(.horizontal, 16)

                        // Step 2 - Destination folder
                        AkiCard {
                            VStack(alignment: .leading, spacing: 12) {
                                AkiSectionHeader(title: "2. THƯ MỤC ĐÍCH", icon: "folder.fill")
                                    .padding(.horizontal, 14).padding(.top, 14)

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Đường dẫn con trong container:")
                                        .font(.caption).foregroundColor(AkiTheme.textSecondary)
                                        .padding(.horizontal, 14)

                                    TextField("Ví dụ: Documents/Resources/1.64.1", text: $vm.destinationPath)
                                        .textFieldStyle(AkiTextFieldStyle())
                                        .padding(.horizontal, 14)

                                    // Quick presets
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 8) {
                                            ForEach(vm.pathPresets, id: \.self) { preset in
                                                Button(preset) { vm.destinationPath = preset }
                                                    .font(.caption)
                                                    .padding(.horizontal, 10).padding(.vertical, 5)
                                                    .background(vm.destinationPath == preset ? AkiTheme.accentGlow : AkiTheme.border.opacity(0.5))
                                                    .foregroundColor(vm.destinationPath == preset ? AkiTheme.accent : AkiTheme.textSecondary)
                                                    .clipShape(Capsule())
                                            }
                                        }
                                        .padding(.horizontal, 14)
                                    }
                                }
                                .padding(.bottom, 14)
                            }
                        }
                        .padding(.horizontal, 16)

                        // Step 3 - Patch file
                        AkiCard {
                            VStack(alignment: .leading, spacing: 12) {
                                AkiSectionHeader(title: "3. GÓI MOD / BẢN VÁ", icon: "doc.zipper")
                                    .padding(.horizontal, 14).padding(.top, 14)

                                if let file = vm.patchFile {
                                    HStack(spacing: 12) {
                                        Image(systemName: "doc.zipper")
                                            .font(.title2)
                                            .foregroundColor(AkiTheme.success)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(file.name).font(.system(size: 13, weight: .semibold)).foregroundColor(AkiTheme.textPrimary).lineLimit(1)
                                            Text(file.sizeString).font(.caption2).foregroundColor(AkiTheme.textSecondary)
                                        }
                                        Spacer()
                                        AkiBadge(text: "Hợp lệ", color: AkiTheme.success)
                                        Button { vm.patchFile = nil } label: {
                                            Image(systemName: "xmark.circle.fill").foregroundColor(AkiTheme.textDisabled)
                                        }
                                    }
                                    .padding(.horizontal, 14).padding(.bottom, 14)
                                } else {
                                    // Check if merge sent a file
                                    if let pending = MergeViewModel.pendingOverwriteURL {
                                        Button {
                                            vm.patchFile = ModFile(url: pending)
                                            MergeViewModel.pendingOverwriteURL = nil
                                        } label: {
                                            HStack {
                                                Image(systemName: "arrow.turn.left.down").foregroundColor(AkiTheme.accent)
                                                Text("Dùng file từ tab Gộp: \(pending.lastPathComponent)")
                                                    .font(.caption).foregroundColor(AkiTheme.textSecondary)
                                            }
                                            .padding(.horizontal, 14).padding(.bottom, 8)
                                        }
                                    }
                                    AkiButton("Chọn file (.zip hoặc .3105)", icon: "folder.badge.plus", style: .ghost) {
                                        showFilePicker = true
                                    }
                                    .padding(.horizontal, 14).padding(.bottom, 14)
                                }
                            }
                        }
                        .padding(.horizontal, 16)

                        // Execute
                        if vm.canExecute {
                            if vm.isExecuting {
                                OverwriteProgressCard(vm: vm)
                                    .padding(.horizontal, 16)
                            } else {
                                VStack(spacing: 8) {
                                    AkiButton("Thực thi Đè File vào Container", icon: "arrow.down.to.line.compact", style: .primary) {
                                        Task { await vm.execute() }
                                    }
                                    Text("⚠️ Yêu cầu TrollStore hoặc jailbreak để ghi đúng container")
                                        .font(.caption2)
                                        .foregroundColor(AkiTheme.warning)
                                        .multilineTextAlignment(.center)
                                }
                                .padding(.horizontal, 16)
                            }
                        }

                        if let result = vm.executeResult {
                            OverwriteResultCard(result: result)
                                .padding(.horizontal, 16)
                        }

                        Spacer(minLength: 32)
                    }
                    .padding(.top, 8)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .fileImporter(isPresented: $showFilePicker, allowedContentTypes: [UTType.zip, UTType(filenameExtension: "3105")!], allowsMultipleSelection: false) { result in
            if let url = try? result.get().first {
                _ = url.startAccessingSecurityScopedResource()
                vm.patchFile = ModFile(url: url)
            }
        }
        .sheet(isPresented: $showAppPicker) {
            AppPickerSheet(vm: vm)
        }
        .onReceive(NotificationCenter.default.publisher(for: .switchToOverwrite)) { _ in
            // handled by ContentView tab switch
        }
    }
}

struct TrollStoreNotice: View {
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(AkiTheme.warning)
            VStack(alignment: .leading, spacing: 2) {
                Text("Cần TrollStore hoặc Jailbreak")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(AkiTheme.warning)
                Text("Với ESign, tính năng ghi container bị giới hạn. Dùng TrollStore để có quyền đầy đủ.")
                    .font(.caption2)
                    .foregroundColor(AkiTheme.textSecondary)
            }
        }
        .padding(12)
        .background(AkiTheme.warning.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(AkiTheme.warning.opacity(0.3), lineWidth: 1))
    }
}

struct OverwriteProgressCard: View {
    @ObservedObject var vm: OverwriteViewModel
    var body: some View {
        AkiCard {
            VStack(spacing: 10) {
                HStack {
                    ProgressView().progressViewStyle(CircularProgressViewStyle(tint: AkiTheme.accent)).scaleEffect(0.8)
                    Text(vm.progressMessage).font(.system(size: 13)).foregroundColor(AkiTheme.textSecondary)
                    Spacer()
                }
                ProgressView(value: vm.progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: AkiTheme.accent))
            }
            .padding(14)
        }
    }
}

struct OverwriteResultCard: View {
    let result: OverwriteResult
    var body: some View {
        AkiCard {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: result.success ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(result.success ? AkiTheme.success : AkiTheme.danger)
                        .font(.title3)
                    Text(result.success ? "Đè file thành công!" : "Thất bại")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(AkiTheme.textPrimary)
                    Spacer()
                }
                HStack(spacing: 20) {
                    StatBadge(label: "Thành công", value: "\(result.succeeded)")
                    StatBadge(label: "Lỗi", value: "\(result.failed)")
                    StatBadge(label: "Bỏ qua", value: "\(result.skipped)")
                }
            }
            .padding(14)
        }
    }
}

struct AppPickerSheet: View {
    @ObservedObject var vm: OverwriteViewModel
    @Environment(\.dismiss) var dismiss
    @State private var search = ""

    var body: some View {
        NavigationView {
            ZStack {
                AkiTheme.background.ignoresSafeArea()
                VStack(spacing: 0) {
                    TextField("Tìm tên app hoặc bundle ID...", text: $search)
                        .textFieldStyle(AkiTextFieldStyle())
                        .padding(14)

                    // Manual bundle ID entry
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Nhập Bundle ID thủ công").font(.caption).foregroundColor(AkiTheme.textSecondary)
                        HStack {
                            TextField("com.garena.game.kgvn", text: $vm.manualBundleID)
                                .textFieldStyle(AkiTextFieldStyle())
                            Button("Chọn") {
                                vm.selectPreset("App", bundleID: vm.manualBundleID)
                                dismiss()
                            }
                            .foregroundColor(AkiTheme.accent)
                            .font(.system(size: 14, weight: .semibold))
                        }
                    }
                    .padding(.horizontal, 14)

                    Divider().background(AkiTheme.border).padding(.top, 10)

                    // Common game presets
                    List {
                        Section(header: Text("GAME PHỔ BIẾN").font(.caption).foregroundColor(AkiTheme.textSecondary)) {
                            ForEach(vm.knownGames.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) || $0.bundleID.localizedCaseInsensitiveContains(search) }) { game in
                                Button {
                                    vm.selectPreset(game.name, bundleID: game.bundleID)
                                    dismiss()
                                } label: {
                                    HStack {
                                        Image(systemName: "gamecontroller.fill")
                                            .foregroundColor(AkiTheme.accent)
                                            .frame(width: 28)
                                        VStack(alignment: .leading) {
                                            Text(game.name).font(.system(size: 14, weight: .semibold)).foregroundColor(AkiTheme.textPrimary)
                                            Text(game.bundleID).font(.caption2).foregroundColor(AkiTheme.textSecondary)
                                        }
                                        Spacer()
                                        if vm.selectedApp?.bundleID == game.bundleID {
                                            Image(systemName: "checkmark").foregroundColor(AkiTheme.accent)
                                        }
                                    }
                                }
                                .listRowBackground(AkiTheme.surfaceHigh)
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Chọn ứng dụng")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đóng") { dismiss() }.foregroundColor(AkiTheme.accent)
                }
            }
        }
    }
}

struct AkiTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(.system(size: 13))
            .foregroundColor(AkiTheme.textPrimary)
            .padding(.horizontal, 12).padding(.vertical, 10)
            .background(AkiTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(AkiTheme.border, lineWidth: 1))
    }
}
