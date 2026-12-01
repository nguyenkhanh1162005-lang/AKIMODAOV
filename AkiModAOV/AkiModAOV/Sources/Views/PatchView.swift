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
                        PageHeader(
                            title: "Bộ Chuyển Đổi",
                            subtitle: "Chuyển đổi .zip ⇄ .3105",
                            icon: "arrow.left.arrow.right"
                        )

                        // Direction toggle
                        AkiCard {
                            VStack(spacing: 14) {
                                AkiSectionHeader(title: "CHIỀU CHUYỂN ĐỔI", icon: "arrow.left.arrow.right")
                                    .padding(.horizontal, 14).padding(.top, 14)

                                HStack(spacing: 0) {
                                    DirectionTab(
                                        title: ".zip → .3105",
                                        icon: "lock.fill",
                                        selected: vm.direction == .zipToPatch
                                    ) { vm.direction = .zipToPatch }

                                    DirectionTab(
                                        title: ".3105 → .zip",
                                        icon: "lock.open.fill",
                                        selected: vm.direction == .patchToZip
                                    ) { vm.direction = .patchToZip }
                                }
                                .background(AkiTheme.surface)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .padding(.horizontal, 14).padding(.bottom, 14)
                            }
                        }
                        .padding(.horizontal, 16)

                        // Source file
                        AkiCard {
                            VStack(alignment: .leading, spacing: 12) {
                                AkiSectionHeader(title: "TỆP NGUỒN", icon: "doc.fill")
                                    .padding(.horizontal, 14).padding(.top, 14)

                                if let file = vm.sourceFile {
                                    HStack(spacing: 12) {
                                        Image(systemName: "doc.zipper").font(.title2).foregroundColor(AkiTheme.success)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(file.name).font(.system(size: 13, weight: .semibold)).foregroundColor(AkiTheme.textPrimary).lineLimit(1)
                                            Text(file.sizeString).font(.caption2).foregroundColor(AkiTheme.textSecondary)
                                        }
                                        Spacer()
                                        Button { vm.sourceFile = nil } label: {
                                            Image(systemName: "xmark.circle.fill").foregroundColor(AkiTheme.textDisabled)
                                        }
                                    }
                                    .padding(.horizontal, 14).padding(.bottom, 14)
                                } else {
                                    AkiButton(vm.direction == .zipToPatch ? "Chọn tệp .zip" : "Chọn tệp .3105", icon: "folder.badge.plus", style: .ghost) {
                                        showFilePicker = true
                                    }
                                    .padding(.horizontal, 14).padding(.bottom, 14)
                                }
                            }
                        }
                        .padding(.horizontal, 16)

                        // Password & output config
                        AkiCard {
                            VStack(alignment: .leading, spacing: 12) {
                                AkiSectionHeader(title: "CẤU HÌNH ĐẦU RA", icon: "slider.horizontal.3")
                                    .padding(.horizontal, 14).padding(.top, 14)

                                VStack(spacing: 10) {
                                    if vm.direction == .patchToZip {
                                        LabeledField(label: "Mật khẩu nguồn .3105 (nếu có)") {
                                            SecureField("Nhập mật khẩu giải mã .3105", text: $vm.sourcePassword)
                                                .textFieldStyle(AkiTextFieldStyle())
                                        }
                                    }
                                    LabeledField(label: "Tên tệp đầu ra") {
                                        TextField("Ví dụ: Skin_Mod_Pro", text: $vm.outputName)
                                            .textFieldStyle(AkiTextFieldStyle())
                                    }
                                    LabeledField(label: "Mật khẩu tệp đầu ra (tùy chọn)") {
                                        SecureField("Để trống nếu không khóa", text: $vm.outputPassword)
                                            .textFieldStyle(AkiTextFieldStyle())
                                    }
                                }
                                .padding(.horizontal, 14).padding(.bottom, 14)
                            }
                        }
                        .padding(.horizontal, 16)

                        // Convert button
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
                                    AkiButton("Lưu / Chia sẻ tệp kết quả", icon: "square.and.arrow.up", style: .primary) {
                                        vm.shareResult(url: result)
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
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: vm.direction == .zipToPatch
                ? [UTType.zip]
                : [UTType(filenameExtension: "3105") ?? UTType.data, UTType.zip],
            allowsMultipleSelection: false
        ) { result in
            if let url = try? result.get().first {
                _ = url.startAccessingSecurityScopedResource()
                vm.sourceFile = ModFile(url: url)
                if vm.outputName.isEmpty { vm.outputName = url.deletingPathExtension().lastPathComponent }
            }
        }
    }
}

struct DirectionTab: View {
    let title: String
    let icon: String
    let selected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 11, weight: .bold))
                Text(title).font(.system(size: 13, weight: .bold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(selected ? AkiTheme.accentGradient : AkiTheme.surface.eraseToAnyView())
            .foregroundColor(selected ? AkiTheme.background : AkiTheme.textSecondary)
        }
    }
}

struct LabeledField<Content: View>: View {
    let label: String
    let content: Content
    init(label: String, @ViewBuilder content: () -> Content) {
        self.label = label; self.content = content()
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.caption).foregroundColor(AkiTheme.textSecondary)
            content
        }
    }
}
