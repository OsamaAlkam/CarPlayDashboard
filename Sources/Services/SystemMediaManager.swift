import Foundation
import MediaPlayer
import SwiftUI

@Observable
final class SystemMediaManager {
    private let player = MPMusicPlayerController.systemMusicPlayer

    var title: String = "Not Playing"
    var artist: String = "Open Apple Music or Spotify"
    var album: String = ""
    var artwork: UIImage?
    var isPlaying: Bool = false
    var currentTime: TimeInterval = 0
    var duration: TimeInterval = 0
    var hasActiveItem: Bool = false

    init() {
        player.beginGeneratingPlaybackNotifications()
        NotificationCenter.default.addObserver(
            forName: .MPMusicPlayerControllerNowPlayingItemDidChange,
            object: player,
            queue: .main
        ) { [weak self] _ in
            self?.refresh()
        }
        NotificationCenter.default.addObserver(
            forName: .MPMusicPlayerControllerPlaybackStateDidChange,
            object: player,
            queue: .main
        ) { [weak self] _ in
            self?.refresh()
        }
        refresh()
    }

    func refresh() {
        isPlaying = (player.playbackState == .playing)
        if let item = player.nowPlayingItem {
            hasActiveItem = true
            title = item.title ?? "Unknown Track"
            artist = item.artist ?? "Unknown Artist"
            album = item.albumTitle ?? ""
            duration = item.playbackDuration
            currentTime = player.currentPlaybackTime.isFinite ? max(0, player.currentPlaybackTime) : 0
            artwork = item.artwork?.image(at: CGSize(width: 320, height: 320))
        } else {
            hasActiveItem = false
            title = "Not Playing"
            artist = "Play music from Apple Music or Spotify"
            album = ""
            duration = 0
            currentTime = 0
            artwork = nil
        }
    }

    func togglePlayPause() {
        if player.playbackState == .playing {
            player.pause()
        } else {
            player.play()
        }
        refresh()
    }

    func nextTrack() {
        player.skipToNextItem()
        refresh()
    }

    func previousTrack() {
        player.skipToPreviousItem()
        refresh()
    }

    func openExternalApp(_ scheme: String) {
        guard let url = URL(string: scheme) else { return }
        UIApplication.shared.open(url)
    }
}
