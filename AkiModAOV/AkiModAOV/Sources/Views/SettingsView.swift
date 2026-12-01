import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var editingURL = false
    @State private var tempURL = ""
    @State private var showLogs = false
    @State private var cacheCleared = false

    var body: some View {
        NavigationView {
            ZStack {
                AkiTheme.background.ignoresSafeArea()
                List {
                    // Header
                    Section {
                        HStack(spacing: 16) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(AkiTheme.accentGradient)
                                    .frame(width: 64, height: 64)
                                Text("AKI")
                                    .font(.system(size: 20, weight: .black))
                                    .foregroundColor(AkiTheme.background)
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text("AKI MOD AOV")
                                    .font(.system(size: 18, weight: .black))
                                    .foregroundColor(AkiTheme.textPrimary)
                                Text("Phiên bản 1.0.0")
                                    .font(.caption)
                                    .foregroundColor(AkiTheme.textSecondary)
                                AkiBadge(text: "No Key Required", color: AkiTheme.success)
                            }
                        }
                        .padding(.vertical, 8)
                        .listRowBackground(AkiTheme.surfaceHigh)
                    }

                    // Server config
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "server.rack").foregroundColor(AkiTheme.accent)
                                Text("Địa chỉ máy chủ").font(.system(size: 14, weight: .semibold)).foregroundColor(AkiTheme.textPrimary)
                                Spacer()
                                Button(editingURL ? "Lưu" : "Sửa") {
                                    if editingURL {
                                        appState.saveServerURL(tempURL)
                                        editingURL = false
                                    } else {
                                        tempURL = appState.serverURL
                                        editingURL = true
                                    }
                                }
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(AkiTheme.accent)
                            }
                            if editingURL {
                                TextField("https://your-server.com", text: $tempURL)
                                    .textFieldStyle(AkiTextFieldStyle())
                                    .autocapitalization(.none)
                                    .keyboardType(.URL)
                            } else {
                                Text(appState.serverURL)
                                    .font(.caption)
                                    .foregroundColor(AkiTheme.textSecondary)
                                    .lineLimit(1)
                            }
                        }
                        .listRowBackground(AkiTheme.surfaceHigh)

                        Button {
                            appState.saveServerURL("https://aki-aov-tools.onrender.com")
                        } label: {
                            HStack {
                                Image(systemName: "arrow.counterclockwise").foregroundColor(AkiTheme.warning)
                                Text("Khôi phục máy chủ mặc định").foregroundColor(AkiTheme.textPrimary).font(.system(size: 14))
                            }
                        }
                        .listRowBackground(AkiTheme.surfaceHigh)
                    } header: {
                        Text("MÁY CHỦ").font(.caption).foregroundColor(AkiTheme.textSecondary)
                    }

                    // Engine status
                    Section {
                        InfoRow(icon: "cpu.fill", label: "Engine", value: "AKI Ready", valueColor: AkiTheme.success)
                        InfoRow(icon: "iphone", label: "Hệ thống hỗ trợ", value: "iOS 16.0+")
                        InfoRow(icon: "lock.shield.fill", label: "Chế độ ký", value: "ESign / TrollStore")
                        InfoRow(icon: "arrow.triangle.merge", label: "Merge Engine", value: "Offline + Cloud")
                    } header: {
                        Text("ENGINE & THÔNG TIN").font(.caption).foregroundColor(AkiTheme.textSecondary)
                    } footer: {
                        Text("Tính năng Đè file yêu cầu TrollStore hoặc Jailbreak để ghi vào container app khác.")
                            .font(.caption2).foregroundColor(AkiTheme.textSecondary)
                    }

                    // Maintenance
                    Section {
                        Button {
                            clearCache()
                            cacheCleared = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { cacheCleared = false }
                        } label: {
                            HStack {
                                Image(systemName: cacheCleared ? "checkmark.circle.fill" : "trash.fill")
                                    .foregroundColor(cacheCleared ? AkiTheme.success : AkiTheme.danger)
                                Text(cacheCleared ? "Đã dọn dẹp!" : "Dọn dẹp Cache & Tạm")
                                    .foregroundColor(AkiTheme.textPrimary).font(.system(size: 14))
                                Spacer()
                            }
                        }
                        .listRowBackground(AkiTheme.surfaceHigh)

                        Button { showLogs = true } label: {
                            HStack {
                                Image(systemName: "doc.text.magnifyingglass").foregroundColor(AkiTheme.info)
                                Text("Xem nhật ký hệ thống").foregroundColor(AkiTheme.textPrimary).font(.system(size: 14))
                                Spacer()
                                Image(systemName: "chevron.right").foregroundColor(AkiTheme.textDisabled)
                            }
                        }
                        .listRowBackground(AkiTheme.surfaceHigh)
                    } header: {
                        Text("BẢO TRÌ").font(.caption).foregroundColor(AkiTheme.textSecondary)
                    }

                    // Credits
                    Section {
                        InfoRow(icon: "person.fill", label: "Người phát triển", value: "AKI MOD AOV")
                        InfoRow(icon: "link", label: "GitHub", value: "nguyenkhanh1162005-lang")
                        InfoRow(icon: "text.bubble.fill", label: "Telegram", value: "@thaydungmodgameioss")
                        HStack {
                            Image(systemName: "c.circle.fill").foregroundColor(AkiTheme.textSecondary)
                            Text("2026 AKI MOD AOV. Phát triển tự do.").font(.caption).foregroundColor(AkiTheme.textSecondary)
                        }
                        .listRowBackground(AkiTheme.surface)
                    } header: {
                        Text("TÁC GIẢ & BẢN QUYỀN").font(.caption).foregroundColor(AkiTheme.textSecondary)
                    }
                }
                .scrollContentBackground(.hidden)
                .listStyle(.insetGrouped)
            }
            .navigationTitle("Cài Đặt")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func clearCache() {
        let tmp = FileManager.default.temporaryDirectory
        if let items = try? FileManager.default.contentsOfDirectory(at: tmp, includingPropertiesForKeys: nil) {
            for item in items where item.pathExtension == "zip" || item.pathExtension == "3105" {
                try? FileManager.default.removeItem(at: item)
            }
        }
    }
}

struct InfoRow: View {
    let icon: String
    let label: String
    let value: String
    var valueColor: Color = AkiTheme.textSecondary
    var body: some View {
        HStack {
            Image(systemName: icon).foregroundColor(AkiTheme.accent).frame(width: 24)
            Text(label).font(.system(size: 14)).foregroundColor(AkiTheme.textPrimary)
            Spacer()
            Text(value).font(.system(size: 13)).foregroundColor(valueColor)
        }
        .listRowBackground(AkiTheme.surfaceHigh)
    }
}
