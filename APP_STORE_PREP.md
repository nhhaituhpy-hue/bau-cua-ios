# Hướng Dẫn Chuẩn Bị Nộp App Lên Apple App Store — Bầu Cua

Tài liệu này tổng hợp toàn bộ các hạng mục kỹ thuật và chính sách đã đạt chuẩn **Apple App Store Review Guidelines** (đặc biệt tuân thủ **Guideline 5.3 — không cờ bạc / không đặt cược** để đạt xếp hạng độ tuổi **4+**) cùng hướng dẫn ghép vào chuỗi *Trò Chơi Dân Gian Việt Nam* cùng **Ô Ăn Quan**.

---

## 1. Các tiêu chuẩn kỹ thuật & chính sách App Store đã đạt sẵn trong mã nguồn

- **Tuân thủ tuyệt đối Apple Guideline 5.3 (Không cờ bạc / Không đặt cược):** Ứng dụng KHÔNG có tính năng đặt cửa, không có tiền ảo, chip cược hay tỷ lệ trả thưởng — chỉ mô phỏng thuần túy thao tác **Đậy nắp → Xáo ngẫu nhiên → Mở nắp** kèm tiếng sáo diều vi vu và tiếng trẻ con hò reo sân đình. Nhờ vậy, ứng dụng đủ điều kiện xếp hạng **4+ (Family-Friendly)** và không bị vướng kiểm duyệt Simulated Gambling.
- **Privacy Manifest (`PrivacyInfo.xcprivacy`) — Bắt buộc từ 05/2024:** Đã tích hợp [PrivacyInfo.xcprivacy](BauCua/Resources/PrivacyInfo.xcprivacy) khai báo rõ `NSPrivacyTracking = false`, `NSPrivacyCollectedDataTypes = []`, và Required Reason API `NSPrivacyAccessedAPICategoryUserDefaults` (`CA92.1`).
- **App Icon chuẩn ITMS-90717:** `AppIcon.png` kích thước `1024×1024`, định dạng **24-bit RGB không có kênh trong suốt (`hasAlpha = no`)**, được kiểm tra tự động trong GitHub Actions CI.
- **Export Compliance (`ITSAppUsesNonExemptEncryption = false`):** Đã khai báo trong `Info.plist`, không bị khựng bước hỏi mã hóa khi upload TestFlight / App Store.
- **iPad Fullscreen & Orientation (`UIRequiresFullScreen = true`):** Khóa màn hình ngang (`LandscapeLeft` & `LandscapeRight`) đồng bộ 100% với **Ô Ăn Quan**, tránh lỗi `ITMS-90474` về iPad Multitasking.
- **Âm thanh tuân thủ Apple HIG:** `AVAudioSession` sử dụng `.ambient` với `.mixWithOthers`, tôn trọng nút gạt im lặng (Silent Switch) và tự tạm dừng khi người chơi thoát ra màn hình chính (`scenePhase`).
- **Chính sách quyền riêng tư song ngữ:** Đã tạo sẵn [PRIVACY_POLICY.md](PRIVACY_POLICY.md).

---

## 2. Bộ thông tin điền sẵn cho App Store Connect

- **App Name (Tên ứng dụng):** `Bầu Cua - Sân Đình Dân Gian` *(tối đa 30 ký tự)*
- **Subtitle (Phụ đề):** `Xóc bát chiếu cói, sáo diều` *(tối đa 30 ký tự)*
- **Bundle ID gợi ý:** Đổi `com.baucua.game` thành tên miền riêng của bạn (cùng hệ với Ô Ăn Quan, ví dụ: `vn.nhhai.baucua` trong `project.yml` và `BauCua.xcodeproj`).
- **Primary Category:** `Games` → Subcategory: `Family` (và phụ: `Board`)
- **Age Rating:** `4+` — trả lời `None` cho tất cả mục (kể cả *Simulated Gambling*, vì ứng dụng **không hề có đặt cược/chip/tiền ảo**; nhớ ghi rõ trong **App Review Notes**: *"This app is a traditional Vietnamese folk dice shaker for family entertainment only. It has no betting, no wagering, no virtual currency, and no gambling mechanics."*).
- **Privacy Policy URL:** `https://github.com/nhhaituhpy-hue/bau-cua-ios/blob/main/PRIVACY_POLICY.md`
- **Support URL:** `https://github.com/nhhaituhpy-hue/bau-cua-ios/issues`
- **App Privacy (Nhãn quyền riêng tư):** Chọn **"No, we do not collect data from this app"**.
- **Keywords (tối đa 100 ký tự):** `bầu cua,bau cua,bầu cua tôm cá,trò chơi dân gian,sân đình,sáo diều,xóc bát,gia đình,vietnam`
- **Description (Mô tả):**
  > Đắm mình trong không gian làng quê Việt Nam xưa với **Bầu Cua - Sân Đình Dân Gian** — trò chơi dân gian mộc mạc trên nền sân gạch đỏ, chiếu cói, mái đình cong và bóng cây đa mát mẻ.
  >
  > **Điểm nổi bật:**
  > - **Không gian sân đình sống động:** Mái đình xưa, sân gạch tàu, chiếu cói viền gấm đỏ, bóng lá cây đa khẽ đung đưa và tiếng **sáo diều vi vu** thư giãn.
  > - **Đúng chất Bầu Cua cổ điển (Không đặt cược):** Tập trung trọn vẹn vào 3 thao tác vui nhộn: **Đậy nắp bát sứ Bát Tràng → Xáo ngẫu nhiên (hoặc lắc máy) → Mở nắp / kéo tay nặn bát**.
  > - **Tiếng trẻ con hò reo rộn ràng:** Khi mở bát xuất hiện **2 mặt giống nhau (Song Hỷ)** hoặc **3 mặt giống nhau (Tam Bảo)**, cả sân đình bùng nổ pháo hoa vàng và tiếng trẻ con hò reo vui tươi; các lượt khác có giọng lồng tiếng Việt ấm áp khi đậy nắp, mở nắp và đọc kết quả bình thường.
  > - **6 linh vật tranh Đông Hồ sắc nét:** Bầu, Cua, Tôm, Cá, Gà, Nai vẽ phong cách khắc gỗ dân gian truyền thống.
  > - **100% Ngoại tuyến & An toàn 4+:** Không đặt cược, không tiền ảo, không quảng cáo, không thu thập dữ liệu.

---

## 3. Khả năng ghép thành Chuỗi Game Dân Gian Việt Nam cùng Ô Ăn Quan

Cả hai dự án **Ô Ăn Quan** (`O ruong`) và **Bầu Cua** (`Bau cua`) đã được thiết kế đồng nhất 100%:
- Cùng bảng màu & hệ thống nút `FolkTheme` + `FolkActionButtonStyle`.
- Cùng hướng màn hình Landscape, cùng bố cục `MainMenuView` (trái: huy hiệu `"TRÒ CHƠI DÂN GIAN VIỆT NAM"` + tiêu đề vàng đồng thư pháp; phải: bảng gỗ sơn mài) và `GameView` (thanh công cụ pill góc trên, hộp thoại giấy sắc phong `FolkConfirmDialog`, Cẩm nang `RulesGuideView`, Cài đặt `SettingsView`).
- Cùng phong cách mỹ thuật sân đình gạch đỏ – chiếu cói – cây đa và biểu tượng ứng dụng gỗ chạm khảm vàng.
- Bạn có thể đăng **2 app riêng lẻ** cùng một Apple Developer Account (liên kết chéo trong App Bundle trên App Store!) **hoặc** gom `OAnQuan` + `BauCua` vào một Hub chọn trò chơi dân gian duy nhất một cách cực kỳ gọn nhẹ.

---

## 4. Các bước nộp lên App Store Connect

1. Đăng ký Bundle ID duy nhất trên [developer.apple.com](https://developer.apple.com) (ví dụ `vn.nhhai.baucua`) và cập nhật `PRODUCT_BUNDLE_IDENTIFIER` trong `project.yml` + `BauCua.xcodeproj`.
2. Tạo ứng dụng mới trên [appstoreconnect.apple.com](https://appstoreconnect.apple.com), điền sẵn bộ thông tin ở mục 2 và đính kèm link `PRIVACY_POLICY.md` công khai.
3. Chụp 4–5 ảnh màn hình ngang (Landscape) cho **iPhone 6.9"** và **iPad 13"**: Màn hình chính mái đình, Chiếu cói bát đang mở, Đang xáo bát, Mở nắp ra 2 mặt / 3 mặt giống nhau hò reo rực rỡ.
4. Archive & upload từ Xcode hoặc qua GitHub Actions macOS runner → Submit for Review (nhớ dán ghi chú App Review Notes khẳng định *no betting / no simulated gambling*).
