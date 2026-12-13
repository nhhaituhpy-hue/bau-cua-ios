import SwiftUI

/// Hộp thoại xác nhận in-game phong cách giấy sắc phong & gỗ sơn mài (đồng bộ 100% với Ô Ăn Quan).
struct FolkConfirmDialog: View {
    let icon: String
    let title: String
    let message: String
    let cancelTitle: String
    let confirmTitle: String
    let onCancel: () -> Void
    let onConfirm: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.62)
                .ignoresSafeArea()
                .onTapGesture {
                    SoundManager.shared.play(.uiTap, volume: 0.5)
                    onCancel()
                }

            VStack(spacing: 14) {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(FolkTheme.lacquerRed)
                    Text(title)
                        .font(.system(size: 20, weight: .black, design: .serif))
                        .foregroundStyle(FolkTheme.lacquerRed)
                        .multilineTextAlignment(.center)
                }

                Text(message)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(FolkTheme.inkBrown)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 6)

                HStack(spacing: 12) {
                    Button {
                        SoundManager.shared.play(.uiTap, volume: 0.6)
                        HapticManager.shared.tap()
                        onCancel()
                    } label: {
                        Text(cancelTitle)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(FolkTheme.parchment)
                            .frame(minWidth: 120)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 11)
                    }
                    .buttonStyle(FolkActionButtonStyle(variant: .secondaryWood))

                    Button {
                        SoundManager.shared.play(.uiTap, volume: 0.72)
                        HapticManager.shared.tap()
                        onConfirm()
                    } label: {
                        Text(confirmTitle)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(FolkTheme.brightGold)
                            .frame(minWidth: 120)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 11)
                    }
                    .buttonStyle(FolkActionButtonStyle(variant: .primaryRed))
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 26)
            .padding(.vertical, 22)
            .frame(maxWidth: 440)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(FolkTheme.parchmentGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(FolkTheme.goldBorderGradient, lineWidth: 3)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(FolkTheme.lacquerRed.opacity(0.32), lineWidth: 1.2)
                            .padding(6)
                    )
                    .shadow(color: Color.black.opacity(0.6), radius: 22, y: 10)
            )
            .padding(.horizontal, 24)
        }
    }
}
