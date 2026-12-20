import ColorEngine
import SwiftUI

struct PlayView: View {
    @Environment(AppModel.self) private var model
    @AppStorage(Settings.colorblindKey) private var colorblind = false
    let session: PlaySession

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Button("Close", systemImage: "xmark") { model.quit() }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .controlSize(.large)
                Spacer()
                Text("Level \(session.game.level)")
                    .font(.headline)
                Spacer()
                Button("Pause", systemImage: "pause.fill") { session.pause() }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .controlSize(.large)
                    .disabled(session.isPaused)
            }

            HUD(session: session)

            Spacer(minLength: 0)

            ZStack {
                BoardView(board: colorblind ? Colorblind.recolored(session.game.board) : session.game.board) { index in
                    session.tap(index)
                }
                .id(session.game.score)
                .transition(.scale(scale: 0.96).combined(with: .opacity))
                .blur(radius: session.isPaused ? 24 : 0)
                .allowsHitTesting(!session.isPaused)

                if session.isPaused {
                    VStack(spacing: 16) {
                        Text("Paused").font(.title2.weight(.bold))
                        Button {
                            session.resume()
                        } label: {
                            Label("Resume", systemImage: "play.fill")
                                .font(.headline)
                                .padding(.horizontal, 12)
                        }
                        .buttonStyle(.glassProminent)
                        .controlSize(.large)
                    }
                }
            }
            .animation(.easeOut(duration: 0.15), value: session.game.score)

            Spacer(minLength: 0)

            Text("+1s for every right tap")
                .font(.footnote)
                .foregroundStyle(Color.textSecondary)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}

/// Score on the left, the clock on the right, and a bar that empties over 60 seconds.
private struct HUD: View {
    let session: PlaySession

    var body: some View {
        let low = session.isLowOnTime
        VStack(spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Score").font(.caption.weight(.semibold)).foregroundStyle(Color.textSecondary)
                    Text(session.game.score, format: .number)
                        .font(.digits(40))
                        .contentTransition(.numericText())
                }
                .accessibilityElement(children: .combine)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(low ? LocalizedStringKey("Hurry") : LocalizedStringKey("Time"))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(low ? Color.danger : Color.textSecondary)
                    Text("\(session.game.timeLeft)s")
                        .font(.digits(40))
                        .foregroundStyle(low ? Color.danger : Color.primary)
                        .contentTransition(.numericText(countsDown: true))
                }
                .accessibilityElement(children: .combine)
            }
            .animation(.snappy, value: session.game.timeLeft)
            .animation(.snappy, value: session.game.score)

            GeometryReader { geo in
                Capsule()
                    .fill(Color.primary.opacity(0.08))
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(low ? Color.danger : Color.accentColor)
                            .frame(width: geo.size.width * CGFloat(session.game.timeLeft) / CGFloat(Game.maxTime))
                    }
            }
            .frame(height: 6)
            .animation(.linear(duration: 0.3), value: session.game.timeLeft)
            .accessibilityHidden(true)
        }
    }
}
