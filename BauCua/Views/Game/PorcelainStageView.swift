import SwiftUI

/// Sân khấu trung tâm trên chiếu cói: Đĩa sứ Bát Tràng cổ điển, 3 viên xúc xắc gỗ tranh Đông Hồ
/// và Nắp bát sứ có thể đậy, xáo rung chân thực và kéo tay "nặn bát" để mở nắp!
struct PorcelainStageView: View {
    @ObservedObject var viewModel: BauCuaViewModel
    let stageSize: CGFloat

    @State private var pulseReady = false

    var body: some View {
        let plateDiameter = stageSize * 0.78
        let dieSize = plateDiameter * 0.305
        let bowlDiameter = plateDiameter * 0.80

        ZStack {
            // 1. Ánh hào quang vàng rực dưới đĩa khi ra 2 mặt hoặc 3 mặt giống nhau
            if viewModel.phase == .revealed, viewModel.currentRoll.tier.isCelebratory {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                FolkTheme.brightGold.opacity(isTriple ? 0.55 : 0.38),
                                FolkTheme.emberRed.opacity(isTriple ? 0.28 : 0.14),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: plateDiameter * 0.15,
                            endRadius: plateDiameter * 0.72
                        )
                    )
                    .frame(width: plateDiameter * 1.38, height: plateDiameter * 1.38)
                    .transition(.opacity.combined(with: .scale(scale: 0.85)))
            }

            // 2. Nhóm Đĩa sứ + 3 xúc xắc gỗ + Nắp bát (cùng rung lắc đồng bộ khi xáo!)
            ZStack {
                // Đĩa sứ Bát Tràng
                AntiquePorcelainPlate(diameter: plateDiameter)

                // 3 viên xúc xắc gỗ tranh Đông Hồ đặt tự nhiên trong lòng đĩa
                ForEach(0..<3, id: \.self) { index in
                    let mascot = viewModel.currentRoll.faces[index]
                    let placement = viewModel.currentRoll.placements[index]
                    let isHighlighted = isDieMatched(mascot)

                    FolkDieView(
                        mascot: mascot,
                        size: dieSize,
                        isMatchedHighlight: isHighlighted,
                        isTripleMatch: isTriple && isHighlighted
                    )
                    .rotationEffect(.degrees(placement.rotationDegrees))
                    .offset(
                        x: placement.normalizedOffsetX * (plateDiameter * 0.37),
                        y: placement.normalizedOffsetY * (plateDiameter * 0.37)
                    )
                    // Ẩn nhẹ xúc xắc trong lúc đang xáo để tránh lộ mặt trước khi mở
                    .opacity(viewModel.phase == .shaking ? 0.0 : 1.0)
                }

                // Vòng sáng dịu gợi ý khi bát đã xáo xong và sẵn sàng mở nắp
                if viewModel.phase == .shaken {
                    Circle()
                        .strokeBorder(FolkTheme.goldBorderGradient, lineWidth: 2.8)
                        .frame(width: bowlDiameter + 14, height: bowlDiameter + 14)
                        .scaleEffect(pulseReady ? 1.045 : 0.985)
                        .opacity(pulseReady ? 0.92 : 0.45)
                        .allowsHitTesting(false)
                }

                // Nắp bát sứ Bát Tràng úp/mở + tương tác chạm & kéo "nặn bát"
                CeramicBowlLidView(
                    diameter: bowlDiameter,
                    isCovering: viewModel.phase.isLidCoveringPlate,
                    isShakenReady: viewModel.phase == .shaken
                )
                .scaleEffect(viewModel.phase.isLidCoveringPlate ? 1.0 : 0.72)
                .rotationEffect(.degrees(viewModel.phase.isLidCoveringPlate ? 0 : -14))
                .offset(lidBaseOffset(plateDiameter: plateDiameter))
                .offset(viewModel.phase.isLidCoveringPlate ? viewModel.lidDragOffset : .zero)
                .gesture(lidInteractionGesture)
                .onTapGesture {
                    handleLidTap()
                }
            }
            .offset(viewModel.shakeOffset)
            .rotationEffect(.degrees(viewModel.shakeAngleDegrees))
            .scaleEffect(viewModel.shakeScale)
        }
        .frame(width: stageSize, height: stageSize)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.15).repeatForever(autoreverses: true)) {
                pulseReady = true
            }
        }
    }

    private var isTriple: Bool {
        if case .tripleMatch = viewModel.currentRoll.tier { return true }
        return false
    }

    private func isDieMatched(_ mascot: Mascot) -> Bool {
        guard viewModel.phase == .revealed else { return false }
        switch viewModel.currentRoll.tier {
        case .doubleMatch(let m), .tripleMatch(let m):
            return m == mascot
        case .normal:
            return false
        }
    }

    private func lidBaseOffset(plateDiameter: CGFloat) -> CGSize {
        if viewModel.phase.isLidCoveringPlate {
            return .zero
        }
        // Khi mở nắp, bát trượt gọn sang góc trên-trái bên cạnh đĩa trên chiếu cói, lộ hoàn toàn 3 xúc xắc
        return CGSize(width: -plateDiameter * 0.56, height: -plateDiameter * 0.44)
    }

    private func handleLidTap() {
        switch viewModel.phase {
        case .openInitial, .revealed:
            viewModel.closeLid()
        case .closed:
            viewModel.shakeBowl()
        case .shaken:
            viewModel.openLid()
        case .shaking:
            break
        }
    }

    /// Hỗ trợ kéo nhẹ nắp bát ("nặn bát") khi bát đang đậy/đã xáo để tự tay mở nắp!
    private var lidInteractionGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard viewModel.phase.canOpenLid else { return }
                let clampedX = max(-110, min(110, value.translation.width))
                let clampedY = max(-110, min(110, value.translation.height))
                viewModel.lidDragOffset = CGSize(width: clampedX, height: clampedY)
            }
            .onEnded { value in
                guard viewModel.phase.canOpenLid else {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                        viewModel.lidDragOffset = .zero
                    }
                    return
                }
                let dist = hypot(value.translation.width, value.translation.height)
                if dist >= 56 {
                    viewModel.openLid()
                } else {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.75)) {
                        viewModel.lidDragOffset = .zero
                    }
                }
            }
    }
}

// MARK: - Đĩa sứ Bát Tràng cổ điển

private struct AntiquePorcelainPlate: View {
    let diameter: CGFloat

    var body: some View {
        ZStack {
            // Bóng đổ êm dưới lòng đĩa lên chiếu cói
            Circle()
                .fill(Color.black.opacity(0.42))
                .frame(width: diameter * 1.03, height: diameter * 1.03)
                .blur(radius: 14)
                .offset(x: 4, y: 12)

            // Vành ngoài đĩa sứ men ngà
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.98, green: 0.97, blue: 0.93),
                            Color(red: 0.91, green: 0.89, blue: 0.84),
                            Color(red: 0.77, green: 0.75, blue: 0.70)
                        ],
                        center: UnitPoint(x: 0.36, y: 0.32),
                        startRadius: diameter * 0.08,
                        endRadius: diameter * 0.56
                    )
                )
                .frame(width: diameter, height: diameter)
                .overlay(
                    Circle()
                        .strokeBorder(FolkTheme.porcelainBlue.opacity(0.65), lineWidth: 2.2)
                )

            // Vòng hoa văn lam cổ Bát Tràng chạy quanh vành đĩa
            Circle()
                .strokeBorder(
                    FolkTheme.porcelainBlue.opacity(0.36),
                    style: StrokeStyle(lineWidth: 5.5, dash: [8, 6])
                )
                .frame(width: diameter * 0.90, height: diameter * 0.90)

            Circle()
                .strokeBorder(FolkTheme.porcelainBlue.opacity(0.55), lineWidth: 1.4)
                .frame(width: diameter * 0.84, height: diameter * 0.84)

            // Lòng đĩa trũng nhẹ hứng ánh sáng sân đình
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.97, green: 0.96, blue: 0.91),
                            Color(red: 0.89, green: 0.88, blue: 0.83),
                            Color(red: 0.82, green: 0.81, blue: 0.77)
                        ],
                        center: UnitPoint(x: 0.44, y: 0.40),
                        startRadius: diameter * 0.05,
                        endRadius: diameter * 0.44
                    )
                )
                .frame(width: diameter * 0.81, height: diameter * 0.81)
                .overlay(
                    Circle()
                        .strokeBorder(Color.black.opacity(0.10), lineWidth: 2)
                )

            // Họa tiết đài sen mờ cổ điển giữa lòng đĩa
            LotusMedallionWatermark(diameter: diameter * 0.46)
                .opacity(0.18)
        }
    }
}

// MARK: - Nắp bát sứ Bát Tràng úp ngược

private struct CeramicBowlLidView: View {
    let diameter: CGFloat
    let isCovering: Bool
    let isShakenReady: Bool

    var body: some View {
        ZStack {
            // Bóng đổ của bát sứ
            Circle()
                .fill(Color.black.opacity(isCovering ? 0.48 : 0.34))
                .frame(width: diameter * 1.02, height: diameter * 1.02)
                .blur(radius: isCovering ? 13 : 9)
                .offset(x: isCovering ? 6 : 4, y: isCovering ? 13 : 8)

            // Thân bát men rạn ngà lam Bát Tràng nhìn từ trên xuống (khối vòm 3D)
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.99, green: 0.98, blue: 0.95),
                            Color(red: 0.92, green: 0.91, blue: 0.87),
                            Color(red: 0.78, green: 0.78, blue: 0.75),
                            Color(red: 0.56, green: 0.57, blue: 0.58)
                        ],
                        center: UnitPoint(x: 0.34, y: 0.30),
                        startRadius: diameter * 0.06,
                        endRadius: diameter * 0.54
                    )
                )
                .frame(width: diameter, height: diameter)
                .overlay(
                    Circle()
                        .strokeBorder(FolkTheme.porcelainBlue.opacity(0.68), lineWidth: 2.2)
                )

            // Hoa văn lam cổ quanh thân bát
            Circle()
                .strokeBorder(
                    FolkTheme.porcelainBlue.opacity(0.45),
                    style: StrokeStyle(lineWidth: 6, dash: [10, 5, 3, 5])
                )
                .frame(width: diameter * 0.84, height: diameter * 0.84)

            Circle()
                .strokeBorder(FolkTheme.porcelainBlue.opacity(0.62), lineWidth: 1.5)
                .frame(width: diameter * 0.75, height: diameter * 0.75)

            // Trôn bát (đế bát úp ngược) tạo điểm cầm chắc tay để nhấc/kéo nắp
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.96, green: 0.95, blue: 0.91),
                            Color(red: 0.85, green: 0.83, blue: 0.78)
                        ],
                        center: UnitPoint(x: 0.38, y: 0.35),
                        startRadius: 4,
                        endRadius: diameter * 0.25
                    )
                )
                .frame(width: diameter * 0.44, height: diameter * 0.44)
                .overlay(
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.9), FolkTheme.porcelainBlue.opacity(0.65), Color.black.opacity(0.28)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3.0
                        )
                )
                .shadow(color: Color.black.opacity(0.24), radius: 5, x: 2, y: 4)

            // Hoa sen xanh giữa trôn bát
            LotusMedallionWatermark(diameter: diameter * 0.30)
                .opacity(0.65)

            // Ánh men bóng nhẹ (ceramic specular glaze)
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.42), Color.white.opacity(0.0)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: diameter * 0.44, height: diameter * 0.22)
                .rotationEffect(.degrees(-32))
                .offset(x: -diameter * 0.17, y: -diameter * 0.21)

            // Nhãn nhỏ tinh tế trên nắp khi đã xáo xong để người chơi biết có thể kéo hoặc chạm mở
            if isShakenReady && isCovering {
                Text("KÉO / MỞ")
                    .font(.system(size: max(9, diameter * 0.068), weight: .black, design: .serif))
                    .tracking(1.0)
                    .foregroundStyle(FolkTheme.brightGold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(FolkTheme.lacquerRed.opacity(0.92))
                            .overlay(Capsule().strokeBorder(FolkTheme.brightGold, lineWidth: 1.1))
                    )
                    .shadow(color: Color.black.opacity(0.45), radius: 4, y: 2)
                    .offset(y: diameter * 0.29)
            }
        }
        .accessibilityLabel(isCovering ? "Nắp bát sứ Bầu Cua" : "Bát sứ đang mở")
    }
}

// MARK: - Viên xúc xắc gỗ tranh Đông Hồ

private struct FolkDieView: View {
    let mascot: Mascot
    let size: CGFloat
    let isMatchedHighlight: Bool
    let isTripleMatch: Bool

    var body: some View {
        let corner = size * 0.20

        ZStack {
            // Hào quang nổi bật nếu viên xúc xắc nằm trong cặp 2 mặt / bộ 3 mặt giống nhau
            if isMatchedHighlight {
                RoundedRectangle(cornerRadius: corner + 3, style: .continuous)
                    .fill(
                        isTripleMatch
                            ? FolkTheme.brightGold.opacity(0.55)
                            : FolkTheme.warmGold.opacity(0.42)
                    )
                    .frame(width: size + 10, height: size + 10)
                    .blur(radius: 5)
            }

            // Bóng khối 3D của viên xúc xắc gỗ trên đĩa sứ
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(Color.black.opacity(0.38))
                .frame(width: size, height: size)
                .offset(x: 2.5, y: 5)
                .blur(radius: 4)

            // Khối viền gỗ gụ sơn mài
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [FolkTheme.warmWood, FolkTheme.darkWood],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .strokeBorder(
                            isMatchedHighlight ? FolkTheme.goldBorderGradient : LinearGradient(
                                colors: [FolkTheme.brightGold.opacity(0.75), FolkTheme.warmGold.opacity(0.45)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: isMatchedHighlight ? 2.4 : 1.4
                        )
                )

            // Mặt tranh Đông Hồ giấy dó lồng khít bên trong khung gỗ
            ZStack(alignment: .bottom) {
                Image(mascot.assetName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size - 8, height: size - 8)
                    .clipShape(RoundedRectangle(cornerRadius: max(4, corner - 3), style: .continuous))

                // Dải tên linh vật nhỏ rõ nét ở cạnh dưới mặt xúc xắc
                Text(mascot.displayName.uppercased())
                    .font(.system(size: max(8.5, size * 0.145), weight: .black, design: .serif))
                    .foregroundStyle(FolkTheme.parchment)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 1.5)
                    .background(
                        Capsule()
                            .fill(FolkTheme.darkWood.opacity(0.84))
                            .overlay(Capsule().strokeBorder(FolkTheme.warmGold.opacity(0.7), lineWidth: 0.7))
                    )
                    .padding(.bottom, 3)
            }
            .frame(width: size - 8, height: size - 8)
        }
        .scaleEffect(isMatchedHighlight ? 1.07 : 1.0)
        .animation(.spring(response: 0.35, dampingFraction: 0.65), value: isMatchedHighlight)
        .accessibilityLabel("Mặt \(mascot.displayName)")
    }
}

// MARK: - Họa tiết đài sen lam Bát Tràng (vector mượt trên mọi kích thước)

private struct LotusMedallionWatermark: View {
    let diameter: CGFloat

    var body: some View {
        ZStack {
            ForEach(0..<8, id: \.self) { i in
                Capsule()
                    .strokeBorder(FolkTheme.porcelainBlue, lineWidth: 1.4)
                    .frame(width: diameter * 0.22, height: diameter * 0.46)
                    .offset(y: -diameter * 0.24)
                    .rotationEffect(.degrees(Double(i) * 45))
            }
            Circle()
                .strokeBorder(FolkTheme.porcelainBlue, lineWidth: 1.5)
                .frame(width: diameter * 0.22, height: diameter * 0.22)
            Circle()
                .fill(FolkTheme.porcelainBlue)
                .frame(width: diameter * 0.08, height: diameter * 0.08)
        }
        .frame(width: diameter, height: diameter)
    }
}
