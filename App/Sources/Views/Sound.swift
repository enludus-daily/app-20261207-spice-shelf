import AVFoundation

/// 効果音（端末の中で作る。録音したファイルは持たない）。
/// 台所：瓶を取るカチッ（ガラス）、戻すコトッ（木）、当たりのチン（小さな鈴）、順違いのコンッ（木の匙）、
/// 入っていないの鈍いトッ、同じ系統の短いふわっ、当てたときのジュワッと上がる 4 音、外れの下がる 2 音、ヒントのポン。
/// 消音スイッチに従い、ほかのアプリの音と混ぜる（.ambient）
@MainActor
final class Sound {
    static let shared = Sound()

    enum Cue: Hashable { case tap, clink, remove, bump, hit, near, miss, family, win, lose, hint }

    static func play(_ cue: Cue, on: Bool) { shared.play(cue, on: on) }

    private let engine = AVAudioEngine()
    private var players: [AVAudioPlayerNode] = []
    private var buffers: [Cue: AVAudioPCMBuffer] = [:]
    private var nextPlayer = 0
    private var prepared = false
    private let rate = 44_100.0
    private lazy var format = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 1)

    /// 音量の段階：操作 0.28・判定 0.4・ヒント 0.5・勝ち負け 0.7
    private func volume(_ cue: Cue) -> Float {
        switch cue {
        case .tap, .clink, .remove, .bump: 0.28
        case .hit, .near, .miss, .family: 0.4
        case .hint: 0.5
        case .win, .lose: 0.7
        }
    }

    private func prepare() -> Bool {
        if prepared { return engine.isRunning || ((try? engine.start()) != nil) }
        guard let format else { return false }
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        for _ in 0..<8 {
            let p = AVAudioPlayerNode()
            engine.attach(p)
            engine.connect(p, to: engine.mainMixerNode, format: format)
            players.append(p)
        }
        prepared = true
        return (try? engine.start()) != nil
    }

    func play(_ cue: Cue, on: Bool) {
        guard on, prepare(), engine.isRunning else { return }
        let buffer: AVAudioPCMBuffer
        if let b = buffers[cue] {
            buffer = b
        } else {
            guard let b = make(cue) else { return }
            buffers[cue] = b
            buffer = b
        }
        let player = players[nextPlayer]
        nextPlayer = (nextPlayer + 1) % players.count
        player.stop()
        player.volume = volume(cue)
        player.scheduleBuffer(buffer, at: nil, options: [])
        player.play()
    }

    private struct Tone {
        var freq: Double
        var amp: Double
        var decay: Double
        var delay: Double = 0
        var glide: Double? = nil
    }

    private func make(_ cue: Cue) -> AVAudioPCMBuffer? {
        switch cue {
        case .tap:
            return render(0.07, noise: 0.02, noiseDecay: 120, tones: [Tone(freq: 900, amp: 0.1, decay: 70)])
        case .clink:
            // ガラスの瓶が触れるカチッ（高い 2 つの倍音）
            return render(0.25, noise: 0.03, noiseDecay: 160, tones: [Tone(freq: 2637, amp: 0.08, decay: 22), Tone(freq: 3951, amp: 0.04, decay: 28)])
        case .remove:
            // 木の棚に戻すコトッ
            return render(0.12, noise: 0.04, noiseDecay: 70, tones: [Tone(freq: 420, amp: 0.12, decay: 50)])
        case .bump:
            return render(0.16, noise: 0.03, noiseDecay: 50, tones: [Tone(freq: 180, amp: 0.14, decay: 30), Tone(freq: 150, amp: 0.1, decay: 30, delay: 0.07)])
        case .hit:
            // 小さな鈴のチン
            return render(0.5, noise: 0, tones: [Tone(freq: 1568, amp: 0.11, decay: 9), Tone(freq: 3136, amp: 0.03, decay: 12)])
        case .near:
            // 木の匙のコンッ
            return render(0.22, noise: 0.02, noiseDecay: 90, tones: [Tone(freq: 784, amp: 0.12, decay: 26), Tone(freq: 1175, amp: 0.04, decay: 30)])
        case .miss:
            return render(0.16, noise: 0.03, noiseDecay: 60, tones: [Tone(freq: 220, amp: 0.1, decay: 35)])
        case .family:
            // 同じ系統：短く上がるふわっ
            return render(0.24, noise: 0, tones: [Tone(freq: 330, amp: 0.09, decay: 18, glide: 520)])
        case .win:
            // フライパンのジュワッ＋上がる 4 音
            let notes = [659.0, 784.0, 988.0, 1319.0]
            return render(1.6, noise: 0.07, noiseDecay: 2.5, tones: notes.enumerated().map { i, f in Tone(freq: f, amp: 0.1, decay: 2.6, delay: 0.1 + Double(i) * 0.12) })
        case .lose:
            return render(0.9, noise: 0, tones: [Tone(freq: 392, amp: 0.1, decay: 4), Tone(freq: 294, amp: 0.1, decay: 3, delay: 0.22)])
        case .hint:
            return render(0.5, noise: 0, tones: [Tone(freq: 880, amp: 0.1, decay: 8), Tone(freq: 1320, amp: 0.07, decay: 8, delay: 0.1)])
        }
    }

    private func render(_ seconds: Double, noise: Double, noiseDecay: Double = 60, tones: [Tone]) -> AVAudioPCMBuffer? {
        guard let format else { return nil }
        let frames = AVAudioFrameCount(seconds * rate)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames), let data = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = frames
        var rng = SeededRandom(seed: 30)
        var phases = Array(repeating: 0.0, count: tones.count)
        for i in 0..<Int(frames) {
            let t = Double(i) / rate
            var v = 0.0
            for (k, p) in tones.enumerated() where t >= p.delay {
                let local = t - p.delay
                var f = p.freq
                if let to = p.glide {
                    let x = min(1, local / max(0.01, seconds - p.delay))
                    f = p.freq + (to - p.freq) * x
                }
                phases[k] += 2 * .pi * f / rate
                let attack = min(1, local / 0.003)
                v += sin(phases[k]) * p.amp * exp(-local * p.decay) * attack
            }
            if noise > 0 {
                v += (rng.double() * 2 - 1) * noise * exp(-t * noiseDecay)
            }
            let tail = min(1, (seconds - t) / 0.01)
            data[i] = Float(max(-1, min(1, v * tail)))
        }
        return buffer
    }
}
