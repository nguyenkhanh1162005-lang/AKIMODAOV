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
                        PageHeader(title: "Đè File", subtitle: "Ghi đè tài nguyên vào container ứng dụng", icon: "arrow.down.to.line.compact")
                        if !vm.hasTrollStore {
                            HStack(spacing: 10) {
                                Image(systemName: "exclamationmark.triangle.fill").foregroundColor(AkiTheme.warning)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Cần TrollStore hoặc Jailbreak").font(.system(size: 12, weight: .bold)).foregroundColor(AkiTheme.warning)
                                    Text("Với ESign, tính năng ghi container bị giới hạn.").font(.caption2).foregroundColor(AkiTheme.textSecondary)
                                }
                            }
                            .padding(12).background(AkiTheme.warning.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(AkiTheme.warning.opacity(0.3), lineWidth: 1))
                            .padding(.horizontal, 16)
                        }
                        AkiCard {
                            VStack(alignment: .leading, spacing: 12) {
                                AkiSectionHeader(title: "1. ỨNG DỤNG MỤC TIÊU", icon: "app.badge").padding(.horizontal, 14).padding(.top, 14)
                                if let app = vm.selectedApp {
                                    HStack(spacing: 12) {
                                        RoundedRectangle(cornerRadius: 10).fill(AkiTheme.accentGlow).frame(width: 42, height: 42)
                                            .overlay(Image(systemName: "gamecontroller.fill").foregroundColor(AkiTheme.accent))
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(app.name).font(.system(size: 14, weight: .semibold)).foregroundColor(AkiTheme.textPrimary)
                                            Text(app.bundleID).font(.caption2).foregroundColor(AkiTheme.textSecondary)
                                        }
                                        Spacer()
                                        Button("Đổi") { showAppPicker = true }.font(.system(size: 12, weight: .semibold)).foregroundColor(AkiTheme.accent)
                                    }
                                    .padding(.horizontal, 14).padding(.bottom, 14)
                                } else {
                                    AkiButton("Chọn ứng dụng", icon: "magnifyingglass", style: .ghost) { showAppPicker = true }.padding(.horizontal, 14)
                                    HStack {
                                        Text("Nhanh:").font(.caption).foregroundColor(AkiTheme.textSecondary)
                                        Button("Liên Quân") { vm.selectPreset("Liên Quân Mobile", bundleID: "com.garena.game.kgvn") }
                                            .font(.caption).padding(.horizontal, 8).padding(.vertical, 4)
                                            .background(AkiTheme.accentGlow).foregroundColor(AkiTheme.accent).clipShape(Capsule())
                                    }
                                    .padding(.horizontal, 14).padding(.bottom, 14)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        AkiCard {
                            VStack(alignment: .leading, spacing: 12) {
                                AkiSectionHeader(title: "2. THƯ MỤC ĐÍCH", icon: "folder.fill").padding(.horizontal, 14).padding(.top, 14)
                                VStack(alignment: .leading, spacing: 8) {
                                    TextField("Ví dụ: Documents/Resources/1.64.1", text: $vm.destinationPath).textFieldStyle(AkiTextFieldStyle()).padding(.horizontal, 14)
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 8) {
                                            ForEach(vm.pathPresets, id: \.self) { preset in
                                                Button(preset) { vm.destinationPath = preset }
                                                    .font(.caption).padding(.horizontal, 10).padding(.vertical, 5)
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
                        AkiCard {
                            VStack(alignment: .leading, spacing: 12) {
                                AkiSectionHeader(title: "3. GÓI MOD", icon: "doc.zipper").padding(.horizontal, 14).padding(.top, 14)
                                if let file = vm.patchFile {
                                    HStack(spacing: 12) {
                                        Image(systemName: "doc.zipper").font(.title2).foregroundColor(AkiTheme.success)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(file.name).font(.system(size: 13, weight: .semibold)).foregroundColor(AkiTheme.textPrimary).lineLimit(1)
                                            Text(file.sizeString).font(.caption2).foregroundColor(AkiTheme.textSecondary)
                                        }
                                        Spacer()
                                        Button { vm.patchFile = nil } label: { Image(systemName: "xmark.circle.fill").foregroundColor(AkiTheme.textDisabled) }
                                    }
                                    .padding(.horizontal, 14).padding(.bottom, 14)
                                } else {
                                    AkiButton("Chọn file (.zip hoặc .3105)", icon: "folder.badge.plus", style: .ghost) { showFilePicker = true }
                                        .padding(.horizontal, 14).padding(.bottom, 14)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        if vm.canExecute {
                            if vm.isExecuting {
                                AkiCard {
                                    VStack(spacing: 10) {
                                        HStack {
                                            ProgressView().progressViewStyle(CircularProgressViewStyle(tint: AkiTheme.accent)).scaleEffect(0.8)
                                            Text(vm.progressMessage).font(.system(size: 13)).foregroundColor(AkiTheme.textSecondary)
                                            Spacer()
                                        }
                                        ProgressView(value: vm.progress).progressViewStyle(LinearProgressViewStyle(tint: AkiTheme.accent))
                                    }
                                    .padding(14)
                                }
                                .padding(.horizontal, 16)
                            } else {
                                VStack(spacing: 8) {
                                    AkiButton("Thực thi Đè File", icon: "arrow.down.to.line.compact", style: .primary) { Task { await vm.execute() } }
                                    Text("⚠️ Yêu cầu TrollStore hoặc jailbreak").font(.caption2).foregroundColor(AkiTheme.warning).multilineTextAlignment(.center)
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                        if let result = vm.executeResult {
                            AkiCard {
                                VStack(spacing: 12) {
                                    HStack {
                                        Image(systemName: result.success ? "checkmark.circle.fill" : "xmark.circle.fill")
                                            .foregroundColor(result.success ? AkiTheme.success : AkiTheme.danger).font(.title3)
                                        Text(result.success ? "Thành công!" : "Thất bại").font(.system(size: 15, weight: .bold)).foregroundColor(AkiTheme.textPrimary)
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
                            .padding(.horizontal, 16)
                        }
                        Spacer(minLength: 32)
                    }
                    .padding(.top, 8)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .fileImporter(isPresented: $showFilePicker, allowedContentTypes: [UTType.zip, UTType(filenameExtension: "3105") ?? UTType.data], allowsMultipleSelection: false) { result in
            if let url = try? result.get().first { _ = url.startAccessingSecurityScopedResource(); vm.patchFile = ModFile(url: url) }
        }
        .sheet(isPresented: $showAppPicker) {
            NavigationView {
                ZStack {
                    AkiTheme.background.ignoresSafeArea()
                    List {
                        ForEach(vm.knownGames) { game in
                            Button { vm.selectPreset(game.name, bundleID: game.bundleID); showAppPicker = false } label: {
                                HStack {
                                    Image(systemName: "gamecontroller.fill").foregroundColor(AkiTheme.accent).frame(width: 28)
                                    VStack(alignment: .leading) {
                                        Text(game.name).font(.system(size: 14, weight: .semibold)).foregroundColor(AkiTheme.textPrimary)
                                        Text(game.bundleID).font(.caption2).foregroundColor(AkiTheme.textSecondary)
                                    }
                                }
                            }
                            .listRowBackground(AkiTheme.surfaceHigh)
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
                .navigationTitle("Chọn ứng dụng")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Đóng") { showAppPicker = false }.foregroundColor(AkiTheme.accent) } }
            }
        }
    }
}
