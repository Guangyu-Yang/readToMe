import AVFoundation
import Foundation

enum PlayerState: String, Sendable {
    case stopped
    case playing
    case paused
}

@Observable
class AudioPlayer: NSObject, AVAudioPlayerDelegate {
    private(set) var state: PlayerState = .stopped
    private var player: AVAudioPlayer?
    var onPlaybackFinished: (() -> Void)?

    func loadAndPlay(url: URL) {
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.delegate = self
            player?.play()
            state = .playing
        } catch {
            state = .stopped
        }
    }

    func pause() {
        guard state == .playing else { return }
        player?.pause()
        state = .paused
    }

    func resume() {
        guard state == .paused else { return }
        player?.play()
        state = .playing
    }

    func togglePlayPause() {
        switch state {
        case .playing: pause()
        case .paused: resume()
        case .stopped: break
        }
    }

    func reset() {
        player?.stop()
        player = nil
        state = .stopped
    }

    // MARK: - AVAudioPlayerDelegate

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        state = .stopped
        onPlaybackFinished?()
    }
}
