//
//  BookAudioView.swift
//  peaceapp
//
//  Created by Codex on 21/05/24.
//

import SwiftUI
import Combine
import AVFoundation

struct BookAudioView: View {
    let book: Book

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var viewModel: AudioPlayerViewModel
    @State private var showsSummary = false

    init(book: Book) {
        self.book = book
        _viewModel = StateObject(wrappedValue: AudioPlayerViewModel(audioURL: book.audioURL))
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: gradientColors,
                startPoint: .top,
                endPoint: .bottom
            )
            .overlay(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.25),
                        Color.clear
                    ],
                    startPoint: .top,
                    endPoint: .center
                )
            )
            .ignoresSafeArea()

            VStack(spacing: 28) {
                header

                coverSymbol

                infoSection

                playbackSection

                Spacer()
            }
            .padding(.top, 32)
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .navigationBarBackButtonHidden(true)
        .onDisappear {
            viewModel.stop()
        }
        .onAppear {
            viewModel.start()
        }
        .background(
            NavigationLink(
                destination: BookDetailsView(book: book),
                isActive: $showsSummary
            ) {
                EmptyView()
            }
            .hidden()
        )
        .alert("Audio Not Available", isPresented: $viewModel.hasAudioError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("We could not load audio for this book right now.")
        }
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text(book.title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)

                if let subtitle = book.subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.8))
                }
            }

            Text(book.description.isEmpty ? "No description available." : book.description)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.85))
                .lineSpacing(4)
                .lineLimit(3)

            Button {
                showsSummary = true
            } label: {
                Text("Learn More")
                    .font(.system(size: 16, weight: .semibold))
                    .underline()
                    .foregroundStyle(.white)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var playbackSection: some View {
        VStack(spacing: 28) {
            AudioProgressView(
                value: Binding(
                    get: { viewModel.currentTime },
                    set: { viewModel.seek(to: $0) }
                ),
                duration: viewModel.duration > 0 ? viewModel.duration : max(viewModel.currentTime, 1),
                isEnabled: viewModel.canPlay,
                onEditingChanged: { editing in
                    if editing {
                        viewModel.pauseIfNeededDuringScrub()
                    } else {
                        viewModel.resumeAfterScrub()
                    }
                },
                formattedTime: viewModel.formattedTime
            )

            HStack(spacing: 36) {
                skipButton(systemImage: "gobackward.10") {
                    viewModel.skip(by: -10)
                }
                .accessibilityLabel("Rewind 10 seconds")

                playButton

                skipButton(systemImage: "goforward.10") {
                    viewModel.skip(by: 10)
                }
                .accessibilityLabel("Forward 10 seconds")
            }
        }
    }

    private func skipButton(systemImage: String, action: @escaping () -> Void) -> some View {
        Button {
            guard viewModel.canPlay else { return }
            action()
        } label: {
            Circle()
                .fill(Color.white.opacity(0.18))
                .frame(width: 58, height: 58)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.4), lineWidth: 1)
                )
                .overlay(
                    Image(systemName: systemImage)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(.white)
                )
        }
        .buttonStyle(.plain)
        .disabled(!viewModel.canPlay)
    }

    private var playButton: some View {
        Button {
            viewModel.togglePlayback()
        } label: {
            Circle()
                .fill(Color.white)
                .frame(width: 86, height: 86)
                .shadow(color: Color.black.opacity(0.25), radius: 14, x: 0, y: 8)
                .overlay(
                    Image(systemName: viewModel.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundStyle(Color(red: 0.16, green: 0.45, blue: 0.80))
                        .offset(x: viewModel.isPlaying ? 0 : 2)
                )
        }
        .buttonStyle(.plain)
        .disabled(!viewModel.canPlay)
    }

    private var header: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Circle()
                    .fill(Color.white.opacity(0.25))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                    )
            }
            .buttonStyle(.plain)

            Spacer()

            Menu {
                if let audioURL = book.audioURL {
                    Button {
                        openURL(audioURL)
                    } label: {
                        Label("Download Audio", systemImage: "headphones")
                    }
                }

                if let pdfURL = book.pdfURL {
                    Button {
                        openURL(pdfURL)
                    } label: {
                        Label("Download PDF", systemImage: "doc.down")
                    }
                }

                Button {
                    showsSummary = true
                } label: {
                    Label("View Summary", systemImage: "text.book.closed")
                }
            } label: {
                Circle()
                    .fill(Color.white.opacity(0.25))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "ellipsis")
                            .font(.system(size: 18, weight: .semibold))
                            .rotationEffect(.degrees(90))
                            .foregroundStyle(.white)
                    )
            }
        }
    }

    private var coverSymbol: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.25))
                .frame(width: 220, height: 220)
                .blur(radius: 12)

            Circle()
                .fill(Color.white.opacity(colorScheme == .dark ? 0.4 : 0.98))
                .frame(width: 160, height: 160)
                .shadow(color: Color.black.opacity(0.12), radius: 16, x: 0, y: 10)
                .overlay(
                    Circle()
                        .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
                )
                .overlay(
                    Circle()
                        .fill(Color.white)
                        .frame(width: 118, height: 118)
                        .overlay {
                            coverArt
                        }
                )
        }
    }

    @ViewBuilder
    private var coverArt: some View {
        if let imageURL = book.coverURL {
            AsyncImage(url: imageURL) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                        .clipShape(Circle())
                        .padding(10)
                case .failure:
                    symbolFallback
                @unknown default:
                    symbolFallback
                }
            }
        } else {
            symbolFallback
        }
    }

    private var symbolFallback: some View {
        Group {
            if let symbol = book.symbolName {
                Image(systemName: symbol)
                    .font(.system(size: 48))
                    .foregroundStyle(Color(red: 0.16, green: 0.45, blue: 0.80))
            } else {
                Image(systemName: "book")
                    .font(.system(size: 48))
                    .foregroundStyle(Color(red: 0.16, green: 0.45, blue: 0.80))
            }
        }
    }

    private var gradientColors: [Color] {
        [
            Color(red: 0.66, green: 0.87, blue: 0.98),
            Color(red: 0.35, green: 0.70, blue: 0.94),
            Color(red: 0.14, green: 0.47, blue: 0.84)
        ]
    }
}

private struct AudioProgressView: View {
    @Binding var value: Double
    let duration: Double
    let isEnabled: Bool
    let onEditingChanged: (Bool) -> Void
    let formattedTime: (Double) -> String

    @State private var isDragging = false

    private let trackHeight: CGFloat = 10
    private let handleWidth: CGFloat = 34

    var body: some View {
        VStack(spacing: 12) {
            GeometryReader { geometry in
                let totalWidth = geometry.size.width
                let safeDuration = max(duration, 0.001)
                let rawProgress = value / safeDuration
                let progress = rawProgress.isFinite ? max(0, min(1, rawProgress)) : 0
                let filledWidth = totalWidth * progress
                let handleOffset = max(0, min(totalWidth - handleWidth, filledWidth - handleWidth / 2))

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.25))
                        .frame(height: trackHeight)

                    Capsule()
                        .fill(Color.white.opacity(0.85))
                        .frame(width: max(handleWidth / 2, filledWidth), height: trackHeight)

                    RoundedRectangle(cornerRadius: handleWidth / 2)
                        .fill(Color.white)
                        .frame(width: handleWidth, height: trackHeight * 1.8)
                        .shadow(color: Color.black.opacity(0.18), radius: 6, x: 0, y: 4)
                        .offset(x: handleOffset)
                }
                .frame(height: handleWidth)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            guard isEnabled else { return }
                            if !isDragging {
                                isDragging = true
                                onEditingChanged(true)
                            }

                            let x = max(0, min(totalWidth, gesture.location.x))
                            let newProgress = x / totalWidth
                            let newValue = Double(newProgress) * safeDuration
                            value = min(max(newValue, 0), safeDuration)
                        }
                        .onEnded { gesture in
                            guard isEnabled else { return }
                            let x = max(0, min(totalWidth, gesture.location.x))
                            let newProgress = x / totalWidth
                            let newValue = Double(newProgress) * safeDuration
                            value = min(max(newValue, 0), safeDuration)
                            if isDragging {
                                onEditingChanged(false)
                                isDragging = false
                            }
                        }
                )
            }
            .frame(height: 44)
            .opacity(isEnabled ? 1 : 0.5)

            HStack {
                Text(formattedTime(value))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))

                Spacer()

                Text(formattedTime(duration))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
    }
}

final class AudioPlayerViewModel: ObservableObject {
    @Published var isPlaying = false
    @Published var currentTime: Double = 0
    @Published var duration: Double = 0
    @Published var canPlay = false
    @Published var hasAudioError = false

    private let audioURL: URL?
    private var player: AVPlayer?
    private var timeObserver: Any?
    private var statusObserver: NSKeyValueObservation?
    private var endObserver: NSObjectProtocol?
    private var wasPlayingBeforeScrub = false
    private var shouldAutoplay = false

    init(audioURL: URL?) {
        self.audioURL = audioURL
        preparePlayer()
    }

    deinit {
        tearDown()
    }

    func start() {
        guard audioURL != nil else {
            hasAudioError = true
            return
        }

        shouldAutoplay = true

        if canPlay {
            play()
        }
    }

    func stop() {
        shouldAutoplay = false
        pause()
        player?.seek(to: .zero)
        currentTime = 0
    }

    func togglePlayback() {
        guard audioURL != nil else {
            hasAudioError = true
            return
        }

        if !canPlay {
            shouldAutoplay = true
            return
        }

        if isPlaying {
            pause()
        } else {
            play()
        }
    }

    func skip(by seconds: Double) {
        guard canPlay else { return }

        let newTime = currentTime + seconds
        seek(to: newTime)
    }

    func seek(to time: Double) {
        guard canPlay, let player else { return }
        let clamped = clamp(time)
        let cmTime = CMTime(seconds: clamped, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        player.seek(to: cmTime, toleranceBefore: .zero, toleranceAfter: .zero)
        currentTime = clamped
    }

    func pauseIfNeededDuringScrub() {
        wasPlayingBeforeScrub = isPlaying
        pause()
    }

    func resumeAfterScrub() {
        if wasPlayingBeforeScrub {
            play()
        }
        wasPlayingBeforeScrub = false
    }

    func formattedTime(_ value: Double) -> String {
        guard value.isFinite, !value.isNaN else { return "00:00" }
        let totalSeconds = Int(value.rounded())
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func preparePlayer() {
        guard let url = audioURL else {
            hasAudioError = true
            canPlay = false
            return
        }

        let playerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: playerItem)
        player?.automaticallyWaitsToMinimizeStalling = true

        statusObserver = playerItem.observe(\.status, options: [.initial, .new]) { [weak self] item, _ in
            DispatchQueue.main.async {
                switch item.status {
                case .readyToPlay:
                    self?.canPlay = true
                    self?.updateDuration(from: item)
                    if self?.shouldAutoplay == true {
                        self?.play()
                    }
                case .failed:
                    self?.hasAudioError = true
                    self?.canPlay = false
                default:
                    break
                }
            }
        }

        timeObserver = player?.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.5, preferredTimescale: CMTimeScale(NSEC_PER_SEC)),
            queue: .main
        ) { [weak self] time in
            guard let self else { return }
            currentTime = time.seconds
            if let currentItem = player?.currentItem {
                updateDuration(from: currentItem)
            }
        }

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: playerItem,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            self.player?.seek(to: .zero)
            self.isPlaying = false
            self.currentTime = 0
            self.shouldAutoplay = false
        }
    }

    private func play() {
        guard canPlay, let player else { return }
        shouldAutoplay = true
        player.play()
        isPlaying = true
    }

    private func pause() {
        player?.pause()
        isPlaying = false
        if !wasPlayingBeforeScrub {
            shouldAutoplay = false
        }
    }

    private func clamp(_ value: Double) -> Double {
        let lowerBound = max(0, value)
        let upperBound = effectiveDuration
        guard upperBound > 0 else { return lowerBound }
        return min(max(value, 0), upperBound)
    }

    private var effectiveDuration: Double {
        if duration.isFinite, duration > 0 {
            return duration
        }
        if let seconds = player?.currentItem?.duration.seconds, seconds.isFinite, seconds > 0 {
            return seconds
        }
        return 0
    }

    private func updateDuration(from item: AVPlayerItem) {
        let direct = item.duration.seconds
        if direct.isFinite, direct > 0 {
            duration = direct
            return
        }

        let assetSeconds = item.asset.duration.seconds
        if assetSeconds.isFinite, assetSeconds > 0 {
            duration = assetSeconds
        }
    }

    private func tearDown() {
        if let timeObserver {
            player?.removeTimeObserver(timeObserver)
        }

        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
        }

        player?.pause()
        statusObserver = nil
        player = nil
    }
}
