# AKI MOD AOV

> Ứng dụng iOS quản lý mod skin Liên Quân Mobile — không cần key, không cần đăng nhập.

---

## Tính năng

| Tab | Chức năng |
|-----|-----------|
| 🔀 Gộp File | Merge nhiều .zip mod thành 1 gói duy nhất (offline + cloud) |
| ⬇️ Đè File | Ghi đè tài nguyên vào container app (cần TrollStore/JB) |
| 🛒 Kho Mod | Tải skin từ danh sách JSON trên GitHub |
| 🔄 Patch | Convert .zip ⇄ .3105 |
| 📁 Thư Mục | Duyệt file trên máy |
| ⚙️ Cài Đặt | Cấu hình server, dọn cache |

---

## Cài đặt lên iPhone (ESign)

### Cách 1 — GitHub Actions (không cần Mac)

1. Fork repo này về tài khoản GitHub của bạn
2. Vào **Actions** → **Build AKI MOD AOV IPA** → **Run workflow**
3. Chờ build xong (~5-8 phút)
4. Tải file `.ipa` từ **Artifacts** hoặc **Releases**
5. Import file `.ipa` vào **ESign** trên iPhone
6. Ký bằng certificate đã có trong ESign → Cài đặt

### Cách 2 — Sideloadly (Mac/PC)
```
1. Cắm iPhone vào máy tính
2. Mở Sideloadly
3. Kéo file .ipa vào
4. Nhập Apple ID
5. Install
```

### Cách 3 — TrollStore (không cần sign)
```
1. Mở TrollStore
2. Nhấn dấu + → chọn file .ipa
3. Install
4. App sẽ có quyền đè file container đầy đủ
```

---

## Tính năng Đè File

Tính năng **Đè file vào container** yêu cầu quyền đặc biệt:

- **TrollStore / Jailbreak** → Hoạt động đầy đủ, ghi trực tiếp vào `/var/mobile/Containers/Data/Application/`
- **ESign thông thường** → Chỉ dùng được Gộp file, Kho Mod, Convert — không ghi được container app khác

---

## Cập nhật Kho Mod

Chỉnh sửa file `docs/mod-catalog.json` để thêm mod mới:

```json
{
  "id": "mod_xxx",
  "name": "Tên skin",
  "hero": "Tên tướng",
  "category": "Skin | Combo | Nút & Hạ",
  "size": 50000000,
  "downloadURL": "link direct download .zip",
  "thumbnailURL": null,
  "version": "1.64.1"
}
```

Upload file .zip mod lên GitHub Releases → dán link vào `downloadURL`.

---

## Cấu trúc project

```
AkiModAOV.xcodeproj/
AkiModAOV/
├── Sources/
│   ├── App/
│   │   ├── AkiModAOVApp.swift      ← Entry point
│   │   └── AppState.swift          ← Global state
│   ├── Views/
│   │   ├── ContentView.swift       ← Tab bar
│   │   ├── MergeView.swift         ← Tab Gộp file
│   │   ├── OverwriteView.swift     ← Tab Đè file
│   │   ├── PatchView.swift         ← Tab Convert
│   │   ├── ModStoreView.swift      ← Tab Kho Mod
│   │   ├── FolderView.swift        ← Tab Thư Mục
│   │   └── SettingsView.swift      ← Tab Cài Đặt
│   ├── Models/
│   │   ├── MergeViewModel.swift
│   │   ├── OverwriteViewModel.swift
│   │   └── PatchViewModel.swift
│   └── Utils/
│       └── AkiTheme.swift          ← Gaming dark theme
└── Resources/
    ├── Info.plist
    └── Assets.xcassets/
        ├── AppIcon.appiconset/     ← Thêm AppIcon.png 1024x1024
        └── AccentColor.colorset/
docs/
└── mod-catalog.json                ← Danh sách mod trong Kho
.github/workflows/
└── build-ipa.yml                   ← Tự động build IPA
```

---

## Thêm icon app

1. Lấy ảnh muốn dùng làm icon, resize thành **1024×1024 px** (PNG)
2. Đặt tên file là `AppIcon.png`
3. Copy vào `AkiModAOV/Resources/Assets.xcassets/AppIcon.appiconset/`
4. Commit & push → GitHub Actions tự build lại

---

## Backend server (tùy chọn)

App mặc định dùng server tại `https://aki-aov-tools.onrender.com`.  
Repo backend: **nguyenkhanh1162005-lang/Aki-AOV-Tools**

Để deploy server riêng:
```bash
# Clone backend repo
git clone https://github.com/nguyenkhanh1162005-lang/Aki-AOV-Tools
cd Aki-AOV-Tools
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8000
```
Sau đó trong app → **Cài Đặt** → **Địa chỉ máy chủ** → đổi sang URL server của bạn.

---

## Liên hệ

- Telegram: [@thaydungmodgameioss](https://t.me/thaydungmodgameioss)
- GitHub: [nguyenkhanh1162005-lang](https://github.com/nguyenkhanh1162005-lang)
