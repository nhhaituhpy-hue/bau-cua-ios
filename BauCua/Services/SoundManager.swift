import AVFoundation
import Foundation

/// Mức âm lượng tiếng sáo diều vi vu nền sân đình.
enum MusicVolumeLevel: String, Codable, CaseIterable, Identifiable, Sendable {
    case low
    case medium
    case high

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .low: return "Nhỏ"
        case .medium: return "Vừa"
        case .high: return "Lớn"
        }
    }

    var gain: Float {
        switch self {
        case .low: return 0.22
        case .medium: return 0.36
        case .high: return 0.54
        }
    }
}

/// Quản lý toàn bộ 3 kênh âm thanh độc lập trên hàng đợi riêng (`com.baucua.audio`)
/// đảm bảo 0ms giật khung hình trên iPhone & iPad:
/// 1. SFX: Tiếng đậy nắp bát sứ, xáo xúc xắc gỗ trong bát, mở nắp, kết quả bình thường & tiếng vỗ tay/trống hội.
/// 2. BGM: Tiếng sáo diều vi vu giữa trưa hè sân đình (lặp vòng mượt, tự hạ nhỏ khi có lồng tiếng & dừng khi ẩn app).
/// 3. Voice & Children Cheering: Lồng tiếng đậy nắp, mở nắp, kết quả bình thường và hợp xướng trẻ con hò reo khi ra 2 mặt / 3 mặt giống nhau!
final class SoundManager: @unchecked Sendable {
    static let shared = SoundManager()

    enum SoundEffect: String, CaseIterable {
        case uiTap = "ui_tap"
        case lidClose = "lid_close"
        case bowlShake = "bowl_shake"
        case lidOpen = "lid_open"
        case resultNormal = "result_normal"
        case cheerDouble = "cheer_double"
        case cheerTriple = "cheer_triple"
    }

    enum VoiceEvent: CaseIterable {
        case closeLid
        case openLid
        case resultNormal
        case doubleCheer
        case tripleCheer

        var leadCandidates: [String] {
            switch self {
            case .closeLid: return ["voice_close_a", "voice_close_b"]
            case .openLid: return ["voice_open_a", "voice_open_b"]
            case .resultNormal: return ["voice_normal_a", "voice_normal_b", "voice_normal_c"]
            case .doubleCheer: return ["voice_double_a", "voice_double_b"]
            case .tripleCheer: return ["voice_triple_a", "voice_triple_b"]
            }
        }

        /// Các giọng trẻ con hò reo phụ phát lệch nhịp tự nhiên tạo không khí đám trẻ sân đình reo hò!
        var crowdCheerLayers: [(name: String, delay: TimeInterval, volume: Float, rate: Float, pan: Float)] {
            switch self {
            case .doubleCheer:
                return [
                    ("voice_kid_cheer_1", 0.26, 0.78, 1.15, -0.38),
                    ("voice_kid_cheer_2", 0.58, 0.72, 1.10, 0.38)
                ]
            case .tripleCheer:
                return [
                    ("voice_kid_triple_1", 0.20, 0.84, 1.16, -0.42),
                    ("voice_kid_cheer_1", 0.52, 0.76, 1.20, 0.42),
                    ("voice_kid_triple_2", 0.88, 0.80, 1.12, -0.22)
                ]
            case .closeLid, .openLid, .resultNormal:
                return []
            }
        }
    }

    private let audioQueue = DispatchQueue(label: "com.baucua.audio", qos: .userInteractive)

    private var _isEnabled: Bool = true
    private var _isMusicEnabled: Bool = true
    private var _musicVolume: MusicVolumeLevel = .medium
    private var _isVoiceEnabled: Bool = true
    private var _isAppActive: Bool = true

    var isEnabled: Bool {
        get { audioQueue.sync { _isEnabled } }
        set { audioQueue.async { self._isEnabled = newValue } }
    }

    var isMusicEnabled: Bool {
        get { audioQueue.sync { _isMusicEnabled } }
        set {
            audioQueue.async { [weak self] in
                guard let self else { return }
                self._isMusicEnabled = newValue
                if newValue && self._isAppActive {
                    self.startBGMInternal()
                } else {
                    self.bgmPlayer?.pause()
                }
            }
        }
    }

    var musicVolume: MusicVolumeLevel {
        get { audioQueue.sync { _musicVolume } }
        set {
            audioQueue.async { [weak self] in
                guard let self else { return }
                self._musicVolume = newValue
                if self.duckRestoreWorkItem == nil {
                    self.bgmPlayer?.setVolume(newValue.gain, fadeDuration: 0.25)
                }
            }
        }
    }

    var isVoiceEnabled: Bool {
        get { audioQueue.sync { _isVoiceEnabled } }
        set {
            audioQueue.async { [weak self] in
                guard let self else { return }
                self._isVoiceEnabled = newValue
                if !newValue {
                    self.stopAllVoicesInternal()
                }
            }
        }
    }

    private var playerPools: [SoundEffect: [AVAudioPlayer]] = [:]
    private var poolIndices: [SoundEffect: Int] = [:]

    private var bgmPlayer: AVAudioPlayer?
    private var voicePlayers: [String: AVAudioPlayer] = [:]
    private var activeVoicePlayers: [AVAudioPlayer] = []
    private var pendingVoiceWorkItems: [DispatchWorkItem] = []
    private var duckRestoreWorkItem: DispatchWorkItem?
    private var voiceVariantCursor: [VoiceEvent: Int] = [:]

    private init() {
        audioQueue.async { [weak self] in
            self?.configureAudioSession()
            self?.preloadSounds()
            self?.preloadBGM()
            self?.preloadVoices()
        }
    }

    // MARK: - Setup & Preloading

    private func configureAudioSession() {
        #if os(iOS)
        do {
            // .ambient tôn trọng công tắc gạt im lặng (Silent Switch) chuẩn Apple App Store HIG
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // Không chặn gameplay nếu hệ thống chưa cho kích hoạt audio session
        }
        #endif
    }

    private func preloadSounds() {
        for effect in SoundEffect.allCases {
            guard let url = Bundle.main.url(forResource: effect.rawValue, withExtension: "wav") else {
                continue
            }
            let poolSize = (effect == .uiTap) ? 3 : 2
            var players: [AVAudioPlayer] = []
            for _ in 0..<poolSize {
                if let player = try? AVAudioPlayer(contentsOf: url) {
                    player.prepareToPlay()
                    players.append(player)
                }
            }
            if !players.isEmpty {
                playerPools[effect] = players
                poolIndices[effect] = 0
            }
        }
    }

    private func preloadBGM() {
        let url = Bundle.main.url(forResource: "bgm_sao_dieu", withExtension: "mp3")
            ?? Bundle.main.url(forResource: "bgm_sao_dieu", withExtension: "m4a")
            ?? Bundle.main.url(forResource: "bgm_sao_dieu", withExtension: "wav")
        guard let url, let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.numberOfLoops = -1
        player.volume = _musicVolume.gain
        player.prepareToPlay()
        bgmPlayer = player
        if _isMusicEnabled && _isAppActive {
            player.play()
        }
    }

    private func preloadVoices() {
        var allNames = Set(VoiceEvent.allCases.flatMap(\.leadCandidates))
        for event in VoiceEvent.allCases {
            for layer in event.crowdCheerLayers {
                allNames.insert(layer.name)
            }
        }

        for name in allNames {
            guard let url = Bundle.main.url(forResource: name, withExtension: "mp3")
                    ?? Bundle.main.url(forResource: name, withExtension: "wav") else {
                continue
            }
            if let player = try? AVAudioPlayer(contentsOf: url) {
                player.enableRate = true
                player.prepareToPlay()
                voicePlayers[name] = player
            }
        }
    }

    // MARK: - BGM Lifecycle & Ducking

    func handleAppSceneActive(_ active: Bool) {
        audioQueue.async { [weak self] in
            guard let self else { return }
            self._isAppActive = active
            if active {
                if self._isMusicEnabled {
                    self.startBGMInternal()
                }
            } else {
                self.bgmPlayer?.pause()
                self.stopAllVoicesInternal()
            }
        }
    }

    private func startBGMInternal() {
        guard let player = bgmPlayer else { return }
        if !player.isPlaying {
            player.volume = _musicVolume.gain
            player.play()
        }
    }

    private func duckBGMInternal(duration: TimeInterval) {
        guard _isMusicEnabled, let player = bgmPlayer, player.isPlaying else { return }
        duckRestoreWorkItem?.cancel()

        let duckedGain = max(0.06, _musicVolume.gain * 0.30)
        player.setVolume(duckedGain, fadeDuration: 0.16)

        let restoreItem = DispatchWorkItem { [weak self] in
            guard let self, self._isMusicEnabled, let p = self.bgmPlayer else { return }
            self.duckRestoreWorkItem = nil
            p.setVolume(self._musicVolume.gain, fadeDuration: 0.55)
        }
        duckRestoreWorkItem = restoreItem
        audioQueue.asyncAfter(deadline: .now() + max(0.45, duration), execute: restoreItem)
    }

    // MARK: - SFX Playback

    func play(_ effect: SoundEffect, volume: Float = 0.88) {
        audioQueue.async { [weak self] in
            guard let self, self._isEnabled,
                  let players = self.playerPools[effect], !players.isEmpty else { return }
            let idx = self.poolIndices[effect] ?? 0
            let player = players[idx % players.count]
            self.poolIndices[effect] = (idx + 1) % players.count

            player.currentTime = 0
            player.volume = volume
            player.play()
        }
    }

    // MARK: - Voice-Over & Children Cheering Playback

    /// Phát lồng tiếng Việt (và hợp xướng tiếng trẻ con hò reo nếu là 2 mặt / 3 mặt giống nhau).
    func playVoice(_ event: VoiceEvent, delay: TimeInterval = 0, volume: Float = 0.96) {
        audioQueue.async { [weak self] in
            guard let self, self._isVoiceEnabled, self._isAppActive else { return }
            self.stopAllVoicesInternal()

            let mainWork = DispatchWorkItem { [weak self] in
                guard let self, self._isVoiceEnabled, self._isAppActive else { return }
                let candidates = event.leadCandidates
                guard !candidates.isEmpty else { return }

                let cursor = self.voiceVariantCursor[event] ?? 0
                let chosenName = candidates[cursor % candidates.count]
                self.voiceVariantCursor[event] = (cursor + 1) % candidates.count

                var totalDuration: TimeInterval = 1.2
                if let leadPlayer = self.voicePlayers[chosenName] {
                    leadPlayer.currentTime = 0
                    leadPlayer.pan = 0.0
                    leadPlayer.rate = (event == .doubleCheer || event == .tripleCheer) ? 1.08 : 1.0
                    leadPlayer.volume = volume
                    leadPlayer.play()
                    self.activeVoicePlayers.append(leadPlayer)
                    totalDuration = max(totalDuration, leadPlayer.duration)
                }

                // Phát thêm lớp giọng trẻ con hò reo rộn ràng lệch nhịp & phân tách trái/phải tạo không khí đám trẻ sân đình!
                for layer in event.crowdCheerLayers {
                    let layerWork = DispatchWorkItem { [weak self] in
                        guard let self, self._isVoiceEnabled, self._isAppActive,
                              let p = self.voicePlayers[layer.name] else { return }
                        p.currentTime = 0
                        p.rate = layer.rate
                        p.pan = layer.pan
                        p.volume = layer.volume
                        p.play()
                        self.activeVoicePlayers.append(p)
                    }
                    self.pendingVoiceWorkItems.append(layerWork)
                    self.audioQueue.asyncAfter(deadline: .now() + layer.delay, execute: layerWork)
                    totalDuration = max(totalDuration, layer.delay + 1.4)
                }

                self.duckBGMInternal(duration: totalDuration + 0.25)
            }

            self.pendingVoiceWorkItems.append(mainWork)
            if delay <= 0.001 {
                mainWork.perform()
            } else {
                self.audioQueue.asyncAfter(deadline: .now() + delay, execute: mainWork)
            }
        }
    }

    func stopVoices() {
        audioQueue.async { [weak self] in
            self?.stopAllVoicesInternal()
        }
    }

    private func stopAllVoicesInternal() {
        for item in pendingVoiceWorkItems {
            item.cancel()
        }
        pendingVoiceWorkItems.removeAll()
        for player in activeVoicePlayers where player.isPlaying {
            player.stop()
        }
        activeVoicePlayers.removeAll()
    }
}
