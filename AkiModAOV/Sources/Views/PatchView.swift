import SwiftUI
import UniformTypeIdentifiers

struct PatchView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = PatchViewModel()
    @State private var showFilePicker = false

    var body: some View {
        NavigationView {
            ZStack {
                AkiTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        PageHeader(title: "Bộ Chuyển Đổi", subtitle: "Chuyển đổi .zip ⇄ .3105", icon: "arrow.left.arrow.right")
                        AkiCard {
                            VStack(spacing: 14) {
                                AkiSectionHeader(title: "CHIỀU CHUYỂN ĐỔI", icon: "arrow.left.arrow.right").padding(.horizontal, 14).padding(.top, 14)
                                HStack(spacing: 0) {
                                    Button(".zip → .3105") { vm.direction = .zipToPatch }
                                        .font(.system(size: 13, weight: .bold)).frame(maxWidth: .infinity).padding(.vertical, 10)
                                        .background(vm.direction == .zipToPatch ? AkiTheme.accentGradient : AkiTheme.surface.eraseToAnyView())
                                        .foregroundColor(vm.direction == .zipToPatch ? AkiTheme.background : AkiTheme.textSecondary)
                                    Button(".3105 → .zip") { vm.direction = .patchToZip }
                                        .font(.system(size: 13, weight: .bold)).frame(maxWidth: .infinity).padding(.vertical, 10)
                                        .background(vm.direction == .patchToZip ? AkiTheme.accentGradient : AkiTheme.surface.eraseToAnyView())
                                        .foregroundColor(vm.direction == .patchToZip ? AkiTheme.background : AkiTheme.textSecondary)
                                }
                                .background(AkiTheme.surface).clipShape(RoundedRectangle(cornerRadius: 10)).padding(.horizontal, 14).padding(.bottom, 14)
                            }
                        }
                        .padding(.horizontal, 16)
                        AkiCard {
                            VStack(alignment: .leading, spacing: 12) {
                                AkiSectionHeader(title: "TỆP NGUỒN", icon: "doc.fill").padding(.horizontal, 14).padding(.top, 14)
                                if let file = vm.sourceFile {
                                    HStack(spacing: 12) {
                                        Image(systemName: "doc.zipper").font(.title2).foregroundColor(AkiTheme.success)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(file.name).font(.system(size: 13, weight: .semibold)).foregroundColor(AkiTheme.textPrimary).lineLimit(1)
                                            Text(file.sizeString).font(.caption2).foregroundColor(AkiTheme.textSecondary)
                                        }
                                        Spacer()
                                        Button { vm.sourceFile = nil } label: { Image(systemName: "xmark.circle.fill").foregroundColor(AkiTheme.textDisabled) }
                                    }
                                    .padding(.horizontal, 14).padding(.bottom, 14)
                                } else {
                                    AkiButton(vm.direction == .zipToPatch ? "Chọn tệp .zip" : "Chọn tệp .3105", icon: "folder.badge.plus", style: .ghost) { showFilePicker = true }
                                        .padding(.horizontal, 14).padding(.bottom, 14)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        AkiCard {
                            VStack(alignment: .leading, spacing: 12) {
                                AkiSectionHeader(title: "CẤU HÌNH ĐẦU RA", icon: "slider.horizontal.3").padding(.horizontal, 14).padding(.top, 14)
                                VStack(spacing: 10) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Tên tệp đầu ra").font(.caption).foregroundColor(AkiTheme.textSecondary)
                                        TextField("Ví dụ: Skin_Mod_Pro", text: $vm.outputName).textFieldStyle(AkiTextFieldStyle())
                                    }
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Mật khẩu đầu ra (tùy chọn)").font(.caption).foregroundColor(AkiTheme.textSecondary)
                                        SecureField("Để trống nếu không khóa", text: $vm.outputPassword).textFieldStyle(AkiTextFieldStyle())
                                    }
                                }
                                .padding(.horizontal, 14).padding(.bottom, 14)
                            }
                        }
                        .padding(.horizontal, 16)
                        if vm.sourceFile != nil {
                            if vm.isConverting {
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
                                AkiButton("Bắt đầu chuyển đổi", icon: "arrow.left.arrow.right", style: .primary) {
                                    Task { await vm.convert(serverURL: appState.serverURL) }
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                        if let result = vm.conversionResult {
                            AkiCard {
                                VStack(spacing: 12) {
                                    HStack {
                                        Image(systemName: "checkmark.circle.fill").foregroundColor(AkiTheme.success).font(.title3)
                                        Text("Chuyển đổi thành công!").font(.system(size: 15, weight: .bold)).foregroundColor(AkiTheme.textPrimary)
                                        Spacer()
                                    }
                                    AkiButton("Lưu / Chia sẻ", icon: "square.and.arrow.up", style: .primary) { vm.shareResult(url: result) }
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
            if let url = try? result.get().first {
                _ = url.startAccessingSecurityScopedResource()
                vm.sourceFile = ModFile(url: url)
                if vm.outputName.isEmpty { vm.outputName = url.deletingPathExtension().lastPathComponent }
            }
        }
    }
}
