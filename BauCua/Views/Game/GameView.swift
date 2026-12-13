import SwiftUI

/// Màn hình chiếu cói xóc bát Bầu Cua cổ điển (Landscape):
/// - Đĩa sứ Bát Tràng & 3 xúc xắc tranh Đông Hồ đặt cân đối chính giữa tấm chiếu cói.
/// - Thanh lịch sử kết quả & 3 nút thao tác (Đậy Nắp • Xáo Ngẫu Nhiên • Mở Nắp) xếp hàng ngang gọn gàng phía dưới.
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

            // Bố cục chính cân đối chính giữa chiếu (iPhone SE -> iPad Pro 13")
            GeometryReader { geo in
                let isCompactHeight = geo.size.height < 460
                let isCompactWidth = geo.size.width < 760
                let horizontalPad = max(12, min(28, geo.size.width * 0.028))
                let topBarReserve: CGFloat = isCompactHeight ? 42 : 52
                let bottomBarReserve: CGFloat = isCompactHeight ? 74 : 96
                let availableStageH = max(180, geo.size.height - topBarReserve - bottomBarReserve - (isCompactHeight ? 18 : 34))
                let availableStageW = geo.size.width - horizontalPad * 2
                let stageSize = min(availableStageH, availableStageW * 0.62, isCompactHeight ? 275 : 500)

                VStack(spacing: isCompactHeight ? 4 : 8) {
                    // 1. Thanh công cụ trên cùng đồng bộ phong cách Ô Ăn Quan
                    topToolbar(isCompactHeight: isCompactHeight, isCompactWidth: isCompactWidth)
                        .padding(.horizontal, horizontalPad)
                        .zIndex(20)

                    // 2. Đĩa sứ & Bát úp nằm cân đối chính giữa tấm chiếu cói
                    Spacer(minLength: 0)

                    PorcelainStageView(viewModel: viewModel, stageSize: stageSize)
                        .frame(maxWidth: .infinity, alignment: .center)

                    Spacer(minLength: 0)

                    // 3. Thanh ngang phía dưới: Lịch sử kết quả + 3 nút thao tác Đậy nắp / Xáo / Mở nắp
                    bottomControlBar(isCompactHeight: isCompactHeight, isCompactWidth: isCompactWidth)
                        .padding(.horizontal, horizontalPad)
                        .zIndex(20)
                }
                .padding(.top, isCompactHeight ? 6 : 12)
                .padding(.bottom, isCompactHeight ? 8 : 16)
                .frame(width: geo.size.width, height: geo.size.height)
            }

            // Lớp hiệu ứng trẻ con hò reo & pháo sáng căn giữa đĩa khi xuất hiện 2 mặt / 3 mặt giống nhau
            if viewModel.isShowingCelebration,
               let tier = viewModel.activeCelebrationTier,
               let token = viewModel.celebrationToken {
                CelebrationOverlayView(roll: viewModel.currentRoll, tier: tier, token: token)
                    .transition(.opacity)
                    .zIndex(30)
            }
        }
        // Ảnh nền sân gạch đỏ & chiếu cói đặt trong .background để giữ đúng khung layout trên iPad
        .background {
            ZStack {
                Image("bg_courtyard")
                    .resizable()
                    .scaledToFill()
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.24),
                        Color.clear,
                        Color.black.opacity(0.26)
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
                .accessibilityLabel(settings.musicEnabled ? "Tắt âm thanh gió & suối" : "Bật âm thanh gió & suối")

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

    // MARK: - Bottom Horizontal Control Bar (Lịch sử kết quả + 3 nút thao tác hàng ngang cân đối)

    private func bottomControlBar(isCompactHeight: Bool, isCompactWidth: Bool) -> some View {
        HStack(spacing: isCompactWidth ? 10 : 16) {
            // Cột trái: Lịch sử các lượt vừa mở (hiển thị bằng hình ảnh trực quan, không chữ rườm rà)
            historyStrip(isCompactHeight: isCompactHeight, isCompactWidth: isCompactWidth)

            // Đường kẻ vàng ngăn cách mảnh
            Rectangle()
                .fill(FolkTheme.warmGold.opacity(0.35))
                .frame(width: 1, height: isCompactHeight ? 34 : 44)

            // Cột phải: 3 nút thao tác chính xếp hàng ngang cân đối
            HStack(spacing: isCompactWidth ? 7 : 11) {
                horizontalActionButton(
                    title: "Đậy Nắp",
                    icon: "tray.and.arrow.down.fill",
                    enabled: viewModel.phase.canCloseLid,
                    variant: viewModel.primaryGuidedAction == .close ? .primaryRed : .secondaryWood,
                    compactHeight: isCompactHeight,
                    compactWidth: isCompactWidth
                ) {
                    viewModel.closeLid()
                }

                horizontalActionButton(
                    title: viewModel.phase == .shaking ? "Đang Xáo..." : "Xáo Ngẫu Nhiên",
                    icon: "dice.fill",
                    enabled: viewModel.phase.canShake,
                    variant: viewModel.primaryGuidedAction == .shake ? .primaryRed : .secondaryWood,
                    compactHeight: isCompactHeight,
                    compactWidth: isCompactWidth
                ) {
                    viewModel.shakeBowl()
                }

                horizontalActionButton(
                    title: "Mở Nắp",
                    icon: "sparkles",
                    enabled: viewModel.phase.canOpenLid,
                    variant: viewModel.primaryGuidedAction == .open ? .jadeAccent : .secondaryWood,
                    compactHeight: isCompactHeight,
                    compactWidth: isCompactWidth
                ) {
                    viewModel.openLid()
                }
            }
        }
        .padding(.horizontal, isCompactWidth ? 10 : 16)
        .padding(.vertical, isCompactHeight ? 8 : 11)
        .frame(maxWidth: 960)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(FolkTheme.darkWood.opacity(0.88))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(FolkTheme.goldBorderGradient, lineWidth: 1.7)
                )
                .shadow(color: Color.black.opacity(0.50), radius: 14, y: 6)
        )
    }

    private func historyStrip(isCompactHeight: Bool, isCompactWidth: Bool) -> some View {
        let maxVisible = isCompactWidth ? 2 : 4
        let iconSide: CGFloat = isCompactHeight ? 22 : 28

        return VStack(alignment: .leading, spacing: 3) {
            Text("Lịch sử")
                .font(.system(size: 10, weight: .bold, design: .serif))
                .foregroundStyle(FolkTheme.warmGold.opacity(0.9))

            if viewModel.history.isEmpty {
                Text("Chưa có lượt mở")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(FolkTheme.parchment.opacity(0.55))
                    .frame(height: iconSide + 6)
            } else {
                HStack(spacing: 6) {
                    ForEach(viewModel.history.prefix(maxVisible)) { item in
                        HStack(spacing: 3) {
                            ForEach(0..<3, id: \.self) { idx in
                                Image(item.faces[idx].assetName)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: iconSide, height: iconSide)
                                    .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                                            .strokeBorder(FolkTheme.warmGold.opacity(0.55), lineWidth: 0.7)
                                    )
                            }
                        }
                        .padding(.horizontal, 5)
                        .padding(.vertical, 3)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(item.tier.isCelebratory ? FolkTheme.lacquerRed.opacity(0.75) : Color.black.opacity(0.34))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .strokeBorder(
                                            item.tier.isCelebratory ? FolkTheme.brightGold : FolkTheme.warmGold.opacity(0.28),
                                            lineWidth: item.tier.isCelebratory ? 1.3 : 0.8
                                        )
                                )
                        )
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func horizontalActionButton(
        title: String,
        icon: String,
        enabled: Bool,
        variant: FolkActionButtonStyle.Variant,
        compactHeight: Bool,
        compactWidth: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: compactWidth ? 5 : 7) {
                Image(systemName: icon)
                    .font(.system(size: compactHeight ? 13.5 : 16, weight: .bold))
                    .foregroundStyle(enabled ? FolkTheme.brightGold : FolkTheme.parchment.opacity(0.35))

                Text(title)
                    .font(.system(size: compactHeight ? 12.5 : 14.5, weight: .bold, design: .serif))
                    .foregroundStyle(enabled ? FolkTheme.brightGold : FolkTheme.parchment.opacity(0.45))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, compactWidth ? 10 : 16)
            .padding(.vertical, compactHeight ? 10 : 13)
            .frame(minWidth: compactWidth ? 96 : 132)
        }
        .disabled(!enabled)
        .opacity(enabled ? 1.0 : 0.54)
        .buttonStyle(FolkActionButtonStyle(variant: variant))
    }
}
