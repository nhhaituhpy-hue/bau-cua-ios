import SwiftUI

/// Màn hình chiếu cói xóc bát Bầu Cua cổ điển (Landscape), đặt trên nền sân gạch đỏ, chiếu cói
/// & bóng tán cây đa mát mẻ, tập trung hoàn toàn vào 3 thao tác thuần dân gian: Đậy nắp – Xáo ngẫu nhiên – Mở nắp.
struct GameView: View {
    @ObservedObject var settings: SettingsStore
    @StateObject private var viewModel: BauCuaViewModel
    let onExitToMenu: () -> Void

    @State private var showRulesSheet = false
    @State private var showSettingsSheet = false
    @State private var showResetConfirm = false

    init(settings: SettingsStore, onExitToMenu: @escaping () -> Void) {
        self.settings = settings
        self.onExitToMenu = onExitToMenu
        _viewModel = StateObject(wrappedValue: BauCuaViewModel(settings: settings))
    }

    var body: some View {
        ZStack {
            // Bắt thao tác lắc vật lý trên iPhone/iPad
            ShakeDetectorView {
                viewModel.handleDeviceShake()
            }
            .frame(width: 0, height: 0)

            // Lớp bóng tán lá cây đa khẽ đung đưa trên chiếu cói
            BanyanShadowOverlay()

            // Bố cục chính đo chuẩn theo màn hình thật (từ iPhone SE đến iPad Pro 13")
            GeometryReader { geo in
                let isCompactHeight = geo.size.height < 460
                let isCompactWidth = geo.size.width < 760
                let horizontalPad = max(12, min(28, geo.size.width * 0.028))
                let dockWidth = min(330, max(238, geo.size.width * (isCompactWidth ? 0.38 : 0.34)))
                let availableStageW = geo.size.width - dockWidth - horizontalPad * 2 - 20
                let availableStageH = geo.size.height - (isCompactHeight ? 58 : 82)
                let stageSize = min(availableStageW, availableStageH, isCompactHeight ? 330 : 520)

                VStack(spacing: isCompactHeight ? 6 : 10) {
                    // Thanh công cụ trên cùng đồng bộ phong cách Ô Ăn Quan
                    topToolbar(isCompactHeight: isCompactHeight, isCompactWidth: isCompactWidth)
                        .padding(.horizontal, horizontalPad)
                        .zIndex(20)

                    // Khu vực sân khấu chiếu cói (trái) + Bảng thao tác 3 bước & Kết quả (phải)
                    HStack(spacing: isCompactWidth ? 12 : 22) {
                        // Sân khấu Đĩa sứ + 3 xúc xắc Đông Hồ + Nắp bát sứ
                        VStack(spacing: 4) {
                            Spacer(minLength: 0)
                            PorcelainStageView(viewModel: viewModel, stageSize: max(220, stageSize))
                            Spacer(minLength: 0)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                        // Bảng điều khiển gỗ sơn mài bên phải
                        controlDock(isCompactHeight: isCompactHeight)
                            .frame(width: dockWidth)
                    }
                    .padding(.horizontal, horizontalPad)
                    .padding(.bottom, isCompactHeight ? 8 : 16)
                }
                .padding(.top, isCompactHeight ? 6 : 12)
                .frame(width: geo.size.width, height: geo.size.height)
            }

            // Lớp hiệu ứng trẻ con hò reo & pháo sáng khi xuất hiện 2 mặt hoặc 3 mặt giống nhau
            if viewModel.isShowingCelebration,
               let tier = viewModel.activeCelebrationTier,
               let token = viewModel.celebrationToken {
                CelebrationOverlayView(roll: viewModel.currentRoll, tier: tier, token: token)
                    .transition(.opacity)
                    .zIndex(30)
            }
        }
        // Ảnh nền sân gạch đỏ & chiếu cói đặt trong .background để không kéo giãn layout iPad
        .background {
            ZStack {
                Image("bg_courtyard")
                    .resizable()
                    .scaledToFill()
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.24),
                        Color.clear,
                        Color.black.opacity(0.22)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .ignoresSafeArea()
        }
        .overlay {
            if showResetConfirm {
                FolkConfirmDialog(
                    icon: "arrow.counterclockwise.circle.fill",
                    title: "Làm mới phiên xóc bát?",
                    message: "Xóa lịch sử các lượt mở bát và đưa bát đĩa về trạng thái ban đầu nhé?",
                    cancelTitle: "Giữ lại",
                    confirmTitle: "Làm mới",
                    onCancel: {
                        withAnimation(.easeOut(duration: 0.16)) { showResetConfirm = false }
                    },
                    onConfirm: {
                        showResetConfirm = false
                        viewModel.resetSession()
                    }
                )
                .transition(.opacity)
            }
        }
        .sheet(isPresented: $showRulesSheet) {
            RulesGuideView()
        }
        .sheet(isPresented: $showSettingsSheet) {
            SettingsView(settings: settings)
        }
        .statusBarHidden(true)
    }

    // MARK: - Top Toolbar (Đồng bộ 100% với Ô Ăn Quan)

    private func topToolbar(isCompactHeight: Bool, isCompactWidth: Bool) -> some View {
        HStack(spacing: isCompactWidth ? 5 : 8) {
            Button {
                SoundManager.shared.play(.uiTap, volume: 0.65)
                HapticManager.shared.tap()
                onExitToMenu()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 12, weight: .bold))
                    Text("Menu")
                        .font(.system(size: 12.5, weight: .bold))
                }
                .foregroundStyle(FolkTheme.parchment)
                .padding(.horizontal, isCompactWidth ? 10 : 14)
                .frame(minHeight: 34)
            }
            .buttonStyle(FolkActionButtonStyle(variant: .subtlePill))

            Text(viewModel.roundNumber == 0 ? "Sân Đình Bầu Cua" : "Lượt \(viewModel.roundNumber)")
                .font(.system(size: 11.5, weight: .semibold, design: .serif))
                .foregroundStyle(FolkTheme.brightGold)
                .padding(.horizontal, 11)
                .frame(minHeight: 32)
                .background(
                    Capsule()
                        .fill(FolkTheme.darkWood.opacity(0.80))
                        .overlay(Capsule().strokeBorder(FolkTheme.warmGold.opacity(0.45), lineWidth: 0.9))
                )
                .lineLimit(1)

            Spacer(minLength: 4)

            if !isCompactWidth {
                Text(viewModel.statusBannerText)
                    .font(.system(size: isCompactHeight ? 11.5 : 12.5, weight: .semibold))
                    .foregroundStyle(FolkTheme.parchment)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .padding(.horizontal, 13)
                    .frame(minHeight: 32)
                    .background(
                        Capsule()
                            .fill(Color.black.opacity(0.48))
                            .overlay(Capsule().strokeBorder(FolkTheme.warmGold.opacity(0.32), lineWidth: 0.8))
                    )

                Spacer(minLength: 4)
            }

            HStack(spacing: isCompactWidth ? 5 : 7) {
                toolbarIconButton(
                    systemImage: settings.musicEnabled ? "wind" : "speaker.slash.fill",
                    enabled: true,
                    compact: isCompactWidth
                ) {
                    settings.musicEnabled.toggle()
                    SoundManager.shared.play(.uiTap, volume: 0.55)
                    HapticManager.shared.tap()
                }
                .accessibilityLabel(settings.musicEnabled ? "Tắt tiếng sáo diều" : "Bật tiếng sáo diều")

                toolbarIconButton(
                    systemImage: "arrow.counterclockwise",
                    enabled: viewModel.roundNumber > 0 || viewModel.phase != .openInitial,
                    compact: isCompactWidth
                ) {
                    SoundManager.shared.play(.uiTap, volume: 0.6)
                    if viewModel.roundNumber > 0 {
                        withAnimation(.easeOut(duration: 0.18)) {
                            showResetConfirm = true
                        }
                    } else {
                        viewModel.resetSession()
                    }
                }
                .accessibilityLabel("Làm mới phiên xóc bát")

                toolbarIconButton(systemImage: "book.closed.fill", enabled: true, compact: isCompactWidth) {
                    SoundManager.shared.play(.uiTap, volume: 0.6)
                    showRulesSheet = true
                }
                .accessibilityLabel("Giới thiệu & cách chơi")

                toolbarIconButton(systemImage: "gearshape.fill", enabled: true, compact: isCompactWidth) {
                    SoundManager.shared.play(.uiTap, volume: 0.6)
                    showSettingsSheet = true
                }
                .accessibilityLabel("Cài đặt")
            }
        }
    }

    private func toolbarIconButton(
        systemImage: String,
        enabled: Bool,
        compact: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: compact ? 13 : 14, weight: .bold))
                .foregroundStyle(enabled ? FolkTheme.parchment : FolkTheme.parchment.opacity(0.32))
                .frame(minWidth: compact ? 34 : 38, minHeight: 34)
        }
        .disabled(!enabled)
        .buttonStyle(FolkActionButtonStyle(variant: .subtlePill))
    }

    // MARK: - Control Dock (3 nút Đậy Nắp / Xáo Ngẫu Nhiên / Mở Nắp + Bảng 6 linh vật hiển thị kết quả)

    private func controlDock(isCompactHeight: Bool) -> some View {
        VStack(spacing: isCompactHeight ? 8 : 12) {
            // 1. Bảng hiển thị 6 linh vật Đông Hồ (chỉ để soi kết quả trực quan — KHÔNG đặt cược)
            VStack(spacing: isCompactHeight ? 5 : 7) {
                HStack {
                    Text(resultPlaqueTitle)
                        .font(.system(size: isCompactHeight ? 11.5 : 13, weight: .bold, design: .serif))
                        .foregroundStyle(FolkTheme.brightGold)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer()
                    if viewModel.phase == .revealed {
                        Text(viewModel.currentRoll.tier.shortBadgeTitle)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(viewModel.currentRoll.tier.isCelebratory ? FolkTheme.brightGold : FolkTheme.parchment.opacity(0.82))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2.5)
                            .background(
                                Capsule()
                                    .fill(viewModel.currentRoll.tier.isCelebratory ? FolkTheme.lacquerRed : Color.black.opacity(0.35))
                            )
                    }
                }

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3),
                    spacing: 6
                ) {
                    ForEach(Mascot.allCases) { mascot in
                        let count = viewModel.phase == .revealed ? viewModel.currentRoll.count(of: mascot) : 0
                        mascotResultTile(mascot: mascot, count: count, compact: isCompactHeight)
                    }
                }
            }

            Divider()
                .overlay(FolkTheme.warmGold.opacity(0.32))

            // 2. Ba nút thao tác chính: Đậy Nắp → Xáo Ngẫu Nhiên → Mở Nắp
            VStack(spacing: isCompactHeight ? 7 : 9) {
                dockActionButton(
                    title: "Đậy Nắp",
                    subtitle: "Úp bát sứ lên đĩa",
                    icon: "tray.and.arrow.down.fill",
                    enabled: viewModel.phase.canCloseLid,
                    variant: viewModel.primaryGuidedAction == .close ? .primaryRed : .secondaryWood,
                    compact: isCompactHeight
                ) {
                    viewModel.closeLid()
                }

                dockActionButton(
                    title: viewModel.phase == .shaking ? "Đang Xáo..." : "Xáo Ngẫu Nhiên",
                    subtitle: viewModel.hasShakenSinceClose ? "Nhấn để xáo thêm lần nữa" : "Xóc đều 3 viên xúc xắc",
                    icon: "dice.fill",
                    enabled: viewModel.phase.canShake,
                    variant: viewModel.primaryGuidedAction == .shake ? .primaryRed : .secondaryWood,
                    compact: isCompactHeight
                ) {
                    viewModel.shakeBowl()
                }

                dockActionButton(
                    title: "Mở Nắp",
                    subtitle: "Khui bát xem kết quả",
                    icon: "sparkles",
                    enabled: viewModel.phase.canOpenLid,
                    variant: viewModel.primaryGuidedAction == .open ? .jadeAccent : .secondaryWood,
                    compact: isCompactHeight
                ) {
                    viewModel.openLid()
                }
            }

            // 3. Dải lịch sử 3 lượt gần nhất (gọn gàng, tinh tế)
            if !viewModel.history.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Lượt vừa mở")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(FolkTheme.warmGold.opacity(0.85))

                    HStack(spacing: 5) {
                        ForEach(viewModel.history.prefix(3)) { item in
                            HStack(spacing: 3) {
                                ForEach(0..<3, id: \.self) { idx in
                                    Image(item.faces[idx].assetName)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 17, height: 17)
                                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                                }
                            }
                            .padding(.horizontal, 5)
                            .padding(.vertical, 3.5)
                            .background(
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .fill(item.tier.isCelebratory ? FolkTheme.lacquerRed.opacity(0.65) : Color.black.opacity(0.32))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                                            .strokeBorder(
                                                item.tier.isCelebratory ? FolkTheme.brightGold.opacity(0.75) : FolkTheme.warmGold.opacity(0.25),
                                                lineWidth: 0.9
                                            )
                                    )
                            )
                        }
                        Spacer(minLength: 0)
                    }
                }
            }
        }
        .padding(isCompactHeight ? 11 : 15)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(FolkTheme.darkWood.opacity(0.86))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(FolkTheme.goldBorderGradient, lineWidth: 1.8)
                )
                .shadow(color: Color.black.opacity(0.50), radius: 16, y: 8)
        )
    }

    private var resultPlaqueTitle: String {
        switch viewModel.phase {
        case .revealed:
            return "Kết quả: \(viewModel.currentRoll.summaryLine)"
        case .shaking:
            return "Đang xáo ngẫu nhiên..."
        case .closed, .shaken:
            return "Bát đang úp kín"
        case .openInitial:
            return "6 Linh Vật Dân Gian"
        }
    }

    private func mascotResultTile(mascot: Mascot, count: Int, compact: Bool) -> some View {
        let isHit = count > 0
        let isMulti = count >= 2

        return ZStack(alignment: .topTrailing) {
            VStack(spacing: 2) {
                Image(mascot.assetName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: compact ? 30 : 38, height: compact ? 30 : 38)
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                    .opacity(viewModel.phase == .revealed ? (isHit ? 1.0 : 0.42) : 0.88)

                Text(mascot.displayName)
                    .font(.system(size: compact ? 9.5 : 10.5, weight: .bold, design: .serif))
                    .foregroundStyle(isHit ? FolkTheme.brightGold : FolkTheme.parchment.opacity(0.75))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, compact ? 4 : 6)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        isMulti
                            ? FolkTheme.lacquerRed.opacity(0.68)
                            : (isHit ? FolkTheme.warmWood.opacity(0.78) : Color.black.opacity(0.28))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(
                                isMulti
                                    ? FolkTheme.brightGold
                                    : (isHit ? FolkTheme.warmGold.opacity(0.85) : FolkTheme.warmGold.opacity(0.22)),
                                lineWidth: isMulti ? 1.7 : 1.0
                            )
                    )
            )

            if count > 0 {
                Text("×\(count)")
                    .font(.system(size: 9.5, weight: .black, design: .rounded))
                    .foregroundStyle(isMulti ? FolkTheme.inkBrown : FolkTheme.parchment)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1.5)
                    .background(
                        Capsule()
                            .fill(isMulti ? FolkTheme.brightGold : FolkTheme.lacquerRed)
                    )
                    .offset(x: 3, y: -3)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.72), value: count)
    }

    private func dockActionButton(
        title: String,
        subtitle: String,
        icon: String,
        enabled: Bool,
        variant: FolkActionButtonStyle.Variant,
        compact: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: compact ? 15 : 17, weight: .bold))
                    .foregroundStyle(enabled ? FolkTheme.brightGold : FolkTheme.parchment.opacity(0.35))
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: compact ? 13.5 : 15, weight: .bold, design: .serif))
                        .foregroundStyle(enabled ? FolkTheme.brightGold : FolkTheme.parchment.opacity(0.45))
                    if !compact {
                        Text(subtitle)
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(enabled ? FolkTheme.parchment.opacity(0.82) : FolkTheme.parchment.opacity(0.35))
                            .lineLimit(1)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(enabled ? FolkTheme.brightGold.opacity(0.8) : FolkTheme.parchment.opacity(0.22))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, compact ? 9 : 11)
        }
        .disabled(!enabled)
        .opacity(enabled ? 1.0 : 0.56)
        .buttonStyle(FolkActionButtonStyle(variant: variant))
    }
}
