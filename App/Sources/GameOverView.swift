import ColorEngine
import SwiftUI

struct GameOverView: View {
    @Environment(AppModel.self) private var model
    @AppStorage(Settings.colorblindKey) private var colorblind = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var shownScore = 0
    @State private var revealed = false
    let summary: GameSummary

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Spacer()
                ShareLink(item: String(localized: "I scored \(summary.score) in Color Game. Can you find the different color?")) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .controlSize(.large)
            }

            ScrollView {
                VStack(spacing: 24) {
                    header
                    details.modifier(Reveal(shown: revealed, delay: 0.15, moves: !reduceMotion))
                    missed.modifier(Reveal(shown: revealed, delay: 0.27, moves: !reduceMotion))
                }
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)

            buttons
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
        .onAppear {
            revealed = true
            // Counts up to the score.
            withAnimation(reduceMotion ? nil : .snappy(duration: 0.8)) { shownScore = summary.score }
        }
    }

    /// Side by side, or stacked at the accessibility text sizes, where half a row is too narrow.
    private var buttons: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Button {
                model.goHome()
            } label: {
                Text("Home").font(.headline).frame(maxWidth: .infinity)
            }
            .buttonStyle(.glass)
            Button {
                model.startGame()
            } label: {
                Text("Play again").font(.headline).frame(maxWidth: .infinity).onAccent()
            }
            .buttonStyle(.glassProminent)
        }
        .controlSize(.extraLarge)
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text(summary.reason == .time ? LocalizedStringKey("Time's up") : LocalizedStringKey("Wrong tile"))
                .font(.headline)
                .foregroundStyle(Color.textSecondary)
            Text(shownScore, format: .number)
                .font(.digits(88))
                .contentTransition(.numericText(value: Double(shownScore)))
                .accessibilityLabel(Text(summary.score, format: .number))
            if summary.isNewBest {
                Label("New best", systemImage: "trophy.fill")
                    .symbolEffect(.bounce, value: revealed)
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.tint.opacity(0.15), in: .capsule)
                    .foregroundStyle(.tint)
            } else {
                Text("Best \(max(summary.previousBest, summary.score))")
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }

    private var details: some View {
        VStack(spacing: 0) {
            row("Level reached", "\(summary.level)")
            Divider()
            row("Hardest grid", "\(summary.maxGridSize) × \(summary.maxGridSize)")
            Divider()
            row("Previous best", "\(summary.previousBest)")
        }
        .padding(.horizontal, 16)
        .background(Color.card, in: .rect(cornerRadius: 18, style: .continuous))
    }

    private func row(_ title: LocalizedStringKey, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(Color.textSecondary)
            Spacer()
            Text(value).font(.body.weight(.semibold)).monospacedDigit()
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    /// The last board with the odd tile outlined (and the wrong tap, if there was one).
    private var missed: some View {
        let board = colorblind ? Colorblind.recolored(summary.board) : summary.board
        return VStack(alignment: .leading, spacing: 12) {
            Text("The one you missed").font(.headline)
            HStack(alignment: .center, spacing: 16) {
                BoardView(board: board, tappedIndex: summary.tappedIndex, highlightOdd: true,
                          spacing: board.size <= 4 ? 6 : 3)
                    .frame(width: 120)
                Text("Only \(summary.board.delta) points lighter. That's level \(summary.level) for you.")
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 18, style: .continuous))
    }
}

/// Fades a card in and slides it up into place.
private struct Reveal: ViewModifier {
    let shown: Bool
    let delay: Double
    let moves: Bool

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown || !moves ? 0 : 24)
            .animation(.smooth(duration: 0.45).delay(delay), value: shown)
    }
}
