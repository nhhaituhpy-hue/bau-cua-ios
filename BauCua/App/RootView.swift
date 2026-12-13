import SwiftUI

/// Điều hướng gốc giữa Màn hình chính sân đình và Chiếu cói xóc bát Bầu Cua,
/// đồng thời quản lý vòng đời tiếng sáo diều vi vu (`scenePhase`) chuẩn iOS.
struct RootView: View {
    @StateObject private var settings = SettingsStore()
    @State private var isPlaying = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            if isPlaying {
                GameView(settings: settings) {
                    SoundManager.shared.stopVoices()
                    withAnimation(.easeInOut(duration: 0.28)) {
                        isPlaying = false
                    }
                }
                .transition(.opacity)
            } else {
                MainMenuView(settings: settings) {
                    withAnimation(.easeInOut(duration: 0.28)) {
                        isPlaying = true
                    }
                }
                .transition(.opacity)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            SoundManager.shared.handleAppSceneActive(true)
        }
        .onChange(of: scenePhase) { phase in
            SoundManager.shared.handleAppSceneActive(phase == .active)
        }
    }
}
