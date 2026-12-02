import SwiftUI
import UniformTypeIdentifiers

struct MergeView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = MergeViewModel()
    @State private var showFilePicker = false
    @State private var showHistory = false

    var body: some View {
        NavigationView {
            ZStack {
                AkiTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        PageHeader(title: "Gộp File Mod", subtitle: "Hợp nhất nhiều .zip thành 1 gói", icon: "arrow.triangle.merge")
                        AkiCard {
                            VStack(spacing: 0) {
                                AkiSectionHeader(title: "DANH SÁCH FILE MOD (.zip)", icon: "doc.zipper")
                                    .padding(.horizontal, 14).padding(.top, 14).padding(.bottom, 10)
                                if vm.selectedFiles.isEmpty {
                                    DropZoneEmpty(action: { showFilePicker = true })
                                } else {
                                    ForEach(Array(vm.selectedFiles.enumerated()), id: \.element.id) { idx, file in
                                        FileRow(file: file, index: idx + 1) { vm.removeFile(file) }
                                        if idx < vm.selectedFiles.count - 1 {
                                            Divider().background(AkiTheme.border).padding(.horizontal, 14)
                                        }
                                    }
                                    AddMoreButton { showFilePicker = true }
                                }
                            }
                            .padding(.bottom, 14)
                        }
                        .padding(.horizontal, 16)
                        if vm.isMerging {
                            MergeProgressCard(vm: vm).padding(.horizontal, 16)
                        }
                        if let result = vm.mergeResult {
                            MergeResultCard(result: result, vm: vm).padding(.horizontal, 16)
                        }
                        if !vm.selectedFiles.isEmpty && !vm.isMerging {
                            VStack(spacing: 10) {
                                AkiButton("Bắt đầu gộp (\(vm.selectedFiles.count) file)", icon: "arrow.triangle.merge", style: vm.selectedFiles.count >= 2 ? .primary : .secondary) {
                                    Task { await vm.startMerge(serverURL: appState.serverURL) }
                                }
                                .disabled(vm.selectedFiles.count < 2)
                                if vm.selectedFiles.count < 2 {
                                    Text("Cần ít nhất 2 file .zip").font(.caption).foregroundColor(AkiTheme.warning)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        Spacer(minLength: 32)
                    }
                    .padding(.top, 8)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showHistory = true } label: {
                        Image(systemName: "clock.arrow.circlepath").foregroundColor(AkiTheme.accent)
                    }
                }
            }
        }
        .fileImporter(isPresented: $showFilePicker, allowedContentTypes: [UTType.zip], allowsMultipleSelection: true) { result in
            if let urls = try? result.get() { vm.addFiles(urls) }
        }
    }
}

struct DropZoneEmpty: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle().fill(AkiTheme.accentGlow).frame(width: 56, height: 56)
                    Image(systemName: "plus.circle.fill").font(.system(size: 28)).foregroundColor(AkiTheme.accent)
                }
                Text("Thêm file mod (.zip)").font(.system(size: 15, weight: .semibold)).foregroundColor(AkiTheme.textPrimary)
                Text("Chọn từ 2 file trở lên").font(.caption).foregroundColor(AkiTheme.textSecondary)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 32)
        }
    }
}

struct FileRow: View {
    let file: ModFile; let index: Int; let onRemove: () -> Void
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8).fill(AkiTheme.accentGlow).frame(width: 36, height: 36)
                Text("\(index)").font(.system(size: 13, weight: .black)).foregroundColor(AkiTheme.accent)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(file.name).font(.system(size: 13, weight: .semibold)).foregroundColor(AkiTheme.textPrimary).lineLimit(1)
                Text(file.sizeString).font(.caption2).foregroundColor(AkiTheme.textSecondary)
            }
            Spacer()
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill").font(.system(size: 18)).foregroundColor(AkiTheme.textDisabled)
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
    }
}

struct AddMoreButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: "plus").font(.system(size: 12, weight: .bold))
                Text("Thêm file").font(.system(size: 13, weight: .semibold))
            }
            .foregroundColor(AkiTheme.accent).frame(maxWidth: .infinity).padding(.vertical, 10).background(AkiTheme.accentGlow)
        }
    }
}

struct MergeProgressCard: View {
    @ObservedObject var vm: MergeViewModel
    var body: some View {
        AkiCard {
            VStack(spacing: 14) {
                HStack {
                    ProgressView().progressViewStyle(CircularProgressViewStyle(tint: AkiTheme.accent)).scaleEffect(0.8)
                    Text(vm.progressMessage).font(.system(size: 13)).foregroundColor(AkiTheme.textSecondary)
                    Spacer()
                    Text("\(Int(vm.progress * 100))%").font(.system(size: 13, weight: .bold)).foregroundColor(AkiTheme.accent)
                }
                ProgressView(value: vm.progress).progressViewStyle(LinearProgressViewStyle(tint: AkiTheme.accent))
            }
            .padding(14)
        }
    }
}

struct MergeResultCard: View {
    let result: MergeResult; @ObservedObject var vm: MergeViewModel
    var body: some View {
        AkiCard {
            VStack(spacing: 14) {
                HStack {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(AkiTheme.success).font(.title3)
                    Text("Gộp thành công!").font(.system(size: 16, weight: .bold)).foregroundColor(AkiTheme.textPrimary)
                    Spacer()
                }
                HStack(spacing: 20) {
                    StatBadge(label: "Tổng file", value: "\(result.totalFiles)")
                    StatBadge(label: "Xung đột", value: "\(result.conflicts)")
                    StatBadge(label: "Dung lượng", value: result.sizeString)
                }
                HStack(spacing: 10) {
                    AkiButton("Lưu / Chia sẻ", icon: "square.and.arrow.up", style: .primary) { vm.shareResult() }
                    AkiButton("Đè file →", icon: "arrow.down.to.line.compact", style: .secondary) { vm.sendToOverwrite() }
                }
            }
            .padding(14)
        }
    }
}
