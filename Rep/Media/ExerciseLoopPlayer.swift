import SwiftUI
import AVKit

private enum ExerciseAudioSession {
    static func configure() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .moviePlayback, options: [.mixWithOthers])
        try? session.setActive(true, options: [])
    }
}

struct ExerciseLoopPlayer: View {
    @Environment(\.colorScheme) private var scheme
    let mediaName: String?
    @State private var player: AVQueuePlayer?
    @State private var looper: AVPlayerLooper?

    var body: some View {
        Group {
            if let player {
                VideoPlayer(player: player)
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "video.slash")
                        .font(.system(size: 48, weight: .ultraLight))
                    Text("Video unavailable")
                        .font(.subheadline.weight(.medium))
                    Text("This exercise is missing its media file")
                        .font(.caption)
                }
                .foregroundStyle(RepTheme.secondary(scheme))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(RepTheme.surface(scheme))
            }
        }
        .frame(height: 210)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .onAppear(perform: prepare)
        .onChange(of: mediaName) { _, _ in prepare() }
        .onDisappear { player?.pause() }
    }

    private func prepare() {
        ExerciseAudioSession.configure()
        player?.pause()
        player = nil
        looper = nil
        guard let mediaName,
              let url = Bundle.main.url(forResource: mediaName, withExtension: "mp4") else { return }
        let item = AVPlayerItem(url: url)
        let queue = AVQueuePlayer()
        looper = AVPlayerLooper(player: queue, templateItem: item)
        player = queue
        queue.isMuted = true
        queue.play()
    }
}
