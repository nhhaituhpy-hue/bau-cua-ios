# Bầu Cua — Trò Chơi Dân Gian Việt Nam (iOS Native SwiftUI)

Ứng dụng **Bầu Cua** phong cách sân đình cổ điển xây dựng hoàn toàn bằng **Swift & SwiftUI native** cho iPhone và iPad (màn hình ngang — Landscape), thiết kế đồng bộ mỹ thuật với **Ô Ăn Quan** để tạo thành chuỗi *Trò Chơi Dân Gian Việt Nam* chuẩn Apple App Store (4+, không đặt cược).

## Tính năng nổi bật

- **Mỹ thuật sân đình đồng bộ với Ô Ăn Quan:**
  - Màn hình chính (`bg_menu`): Mái đình xưa, đèn lồng đỏ, sân gạch đỏ, chiếu cói và gốc cây đa cổ thụ rợp bóng mát.
  - Sân chơi (`bg_courtyard`): Chiếu cói viền gấm đỏ trải trên nền gạch tàu, phủ bóng lá cây đa khẽ đung đưa (`BanyanShadowOverlay`).
  - **6 linh vật tranh Đông Hồ sắc nét:** Bầu, Cua, Tôm, Cá, Gà, Nai trên 3 viên xúc xắc gỗ sơn mài đặt trong đĩa sứ & bát úp men lam Bát Tràng.
- **Đúng 3 thao tác thuần túy — Không đặt cược:**
  1. **Đậy Nắp:** Úp bát sứ lên đĩa kèm tiếng sứ va chạm và lồng tiếng Việt.
  2. **Xáo Ngẫu Nhiên:** Nhấn nút hoặc **lắc vật lý iPhone/iPad** để xóc ngẫu nhiên công bằng 3 viên xúc xắc với hiệu ứng rung bát, tiếng xúc xắc lách cách và phản hồi rung haptic.
  3. **Mở Nắp:** Nhấn nút hoặc **kéo tay trực tiếp nắp bát ("nặn bát")** để mở nắp công bố kết quả.
- **Âm thanh đậm hồn quê Việt:**
  - **Nhạc nền tiếng sáo diều vi vu** (`bgm_sao_dieu.wav`) lặp vòng êm dịu, tự hạ nhỏ (ducking) khi có lồng tiếng và tự tạm dừng khi ẩn ứng dụng.
  - **Tiếng trẻ con hò reo rộn ràng** kèm trống hội, vỗ tay, pháo hoa vàng và bong bóng reo hò khi xuất hiện **2 mặt giống nhau (Song Hỷ)** hoặc **3 mặt giống nhau (Tam Bảo)**.
  - Lồng tiếng Việt ấm áp khi đậy nắp, mở nắp và kết quả bình thường (3 mặt khác nhau).
- **Sẵn sàng đăng tải Apple App Store:** Đầy đủ `PrivacyInfo.xcprivacy`, `ITSAppUsesNonExemptEncryption = false`, `AppIcon.png` 1024×1024 RGB không kênh alpha, `UIRequiresFullScreen = true`, Unit Tests (`BauCuaTests`) và GitHub Actions CI.

## Cách mở và chạy trên Xcode (macOS)

1. Mở trực tiếp `BauCua.xcodeproj` bằng **Xcode 15 trở lên** (hoặc chạy `xcodegen generate` từ `project.yml`).
2. Chọn scheme **BauCua** và chọn iPhone / iPad Simulator hoặc thiết bị thật.
3. Nhấn **Cmd + R** để chạy ứng dụng, hoặc **Cmd + U** để chạy bộ kiểm thử `BauCuaTests`.

## Cấu trúc thư mục

```text
BauCua/
├── App/               # BauCuaApp (khóa Landscape), RootView
├── Core/
│   ├── Models/        # Mascot, BowlPhase, OutcomeTier, RollResult
│   └── Engine/        # BauCuaEngine (xáo ngẫu nhiên công bằng, phân loại 2/3 mặt, rải vị trí không đè nhau)
├── Services/          # SoundManager (Sáo diều BGM + SFX + Lồng tiếng & Trẻ con hò reo), HapticManager, SettingsStore
├── ViewModels/        # BauCuaViewModel (chu trình Đậy nắp → Xáo → Mở nắp, kéo nặn bát, lắc máy)
├── Views/
│   ├── Theme/         # FolkTheme & FolkActionButtonStyle (đồng bộ 100% với Ô Ăn Quan)
│   ├── Menu/          # MainMenuView
│   ├── Game/          # GameView, PorcelainStageView, CelebrationOverlayView, BanyanShadowOverlay, ShakeDetectorView, FolkDialogOverlay
│   └── Sheets/        # RulesGuideView, SettingsView
└── Resources/
    ├── Assets.xcassets/  # AppIcon, bg_menu, bg_courtyard, mascot_bau/cua/tom/ca/ga/nai, AccentColor
    ├── Sounds/           # bgm_sao_dieu.wav, SFX sứ/xúc xắc/vỗ tay + lồng tiếng & trẻ con hò reo (.mp3)
    ├── Info.plist
    └── PrivacyInfo.xcprivacy
BauCuaTests/
└── BauCuaEngineTests.swift
```
