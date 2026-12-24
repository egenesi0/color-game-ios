import ColorEngine
import SwiftUI

struct PlayView: View {
    @Environment(AppModel.self) private var model
    @AppStorage(Settings.colorblindKey) private var colorblind = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let session: PlaySession

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Button("Close", systemImage: "xmark") { model.quit() }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .controlSize(.large)
                    .disabled(session.game.isOver)
                Spacer()
                Text("Level \(session.game.level)")
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Spacer()
                Button("Pause", systemImage: "pause.fill") { session.pause() }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .controlSize(.large)
                    .disabled(session.isPaused || session.game.isOver)
            }

            HUD(session: session)

            Spacer(minLength: 0)

            ZStack {
                let turn = session.game.score
                BoardView(board: colorblind ? Colorblind.recolored(session.game.board) : session.game.board,
                          tappedIndex: session.game.tappedIndex, highlightOdd: session.game.isOver) { index in
                    session.tap(index, turn: turn)
                }
                .id(turn)
                // The new board pops in; the old one goes at once, so it's never in the way of a tap.
                .transition(.asymmetric(insertion: reduceMotion ? .opacity : .scale(scale: 0.92).combined(with: .opacity),
                                        removal: .identity))
                .modifier(Shake(trigger: session.game.tappedIndex != nil, enabled: !reduceMotion))
                .blur(radius: session.isPaused ? 24 : 0)
                .allowsHitTesting(!session.isPaused && !session.game.isOver)

                if session.isPaused {
                    VStack(spacing: 16) {
                        Text("Paused").font(.title2.weight(.bold))
                        Button {
                            session.resume()
                        } label: {
                            Label("Resume", systemImage: "play.fill")
                                .font(.headline)
                                .padding(.horizontal, 12)
                                .onAccent()
                        }
                        .buttonStyle(.glassProminent)
                        .controlSize(.large)
                    }
                }
            }
            .animation(.snappy(duration: 0.22), value: session.game.score)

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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let session: PlaySession

    var body: some View {
        let low = session.isLowOnTime
        let beats = low && !reduceMotion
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
                        // One beat per second at the end of the game.
                        .keyframeAnimator(initialValue: 1.0, trigger: low ? session.game.timeLeft : 0) { view, scale in
                            view.scaleEffect(beats ? scale : 1, anchor: .trailing)
                        } keyframes: { _ in
                            CubicKeyframe(1.14, duration: 0.1)
                            SpringKeyframe(1.0, duration: 0.35)
                        }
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
                            .fill(low ? AnyShapeStyle(Color.danger) : AnyShapeStyle(.tint))
                            .frame(width: geo.size.width * CGFloat(session.game.timeLeft) / CGFloat(Game.maxTime))
                    }
            }
            .frame(height: 6)
            .animation(.linear(duration: 0.3), value: session.game.timeLeft)
            .accessibilityHidden(true)
        }
    }
}

/// A quick side-to-side shake when `trigger` changes (a wrong tap).
private struct Shake: ViewModifier {
    let trigger: Bool
    let enabled: Bool

    func body(content: Content) -> some View {
        let enabled = enabled
        return content.keyframeAnimator(initialValue: 0.0, trigger: trigger) { view, x in
            view.offset(x: enabled ? x : 0)
        } keyframes: { _ in
            LinearKeyframe(-12, duration: 0.06)
            LinearKeyframe(11, duration: 0.09)
            LinearKeyframe(-8, duration: 0.09)
            LinearKeyframe(5, duration: 0.08)
            SpringKeyframe(0, duration: 0.2)
        }
    }
}
