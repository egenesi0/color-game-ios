import ColorEngine
import SwiftUI

struct GameOverView: View {
    @Environment(AppModel.self) private var model
    @AppStorage(Settings.colorblindKey) private var colorblind = false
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
                    details
                    missed
                }
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)

            HStack(spacing: 12) {
                Button {
                    model.goHome()
                } label: {
                    Text("Home").font(.headline).frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
                Button {
                    model.startGame()
                } label: {
                    Text("Play again").font(.headline).frame(maxWidth: .infinity)
                }
                .buttonStyle(.glassProminent)
            }
            .controlSize(.extraLarge)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text(summary.reason == .time ? LocalizedStringKey("Time's up") : LocalizedStringKey("Wrong tile"))
                .font(.headline)
                .foregroundStyle(Color.textSecondary)
            Text(summary.score, format: .number)
                .font(.digits(88))
            if summary.isNewBest {
                Label("New best", systemImage: "trophy.fill")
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
