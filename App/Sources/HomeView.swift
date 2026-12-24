import SwiftUI

struct HomeView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 28) {
            HStack {
                Spacer()
                Button("Settings", systemImage: "gearshape") { model.showSettings = true }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .controlSize(.large)
            }

            Spacer(minLength: 0)

            VStack(spacing: 8) {
                Text("Color Game")
                    .font(.system(.largeTitle, design: .rounded, weight: .heavy))
                Text("Find the different color!")
                    .font(.title3)
                    .foregroundStyle(Color.textSecondary)
            }
            .multilineTextAlignment(.center)

            DecoGrid()
                .frame(maxWidth: 220)

            HStack(spacing: 12) {
                StatTile(title: "Best", value: model.stats.best, systemImage: "trophy.fill")
                StatTile(title: "Played", value: model.stats.played)
                StatTile(title: "Average", value: model.stats.average)
            }

            Spacer(minLength: 0)

            Button {
                model.startGame()
            } label: {
                Label("Start", systemImage: "play.fill")
                    .font(.title3.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .onAccent()
            }
            .buttonStyle(.glassProminent)
            .controlSize(.extraLarge)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
    }
}

/// A small board whose odd tile slowly fades lighter and back.
private struct DecoGrid: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lighter = false

    var body: some View {
        Grid(horizontalSpacing: 8, verticalSpacing: 8) {
            ForEach(0..<4, id: \.self) { row in
                GridRow {
                    ForEach(0..<4, id: \.self) { col in
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Deco.color(row * 4 + col))
                            .opacity(row * 4 + col == Deco.oddIndex ? (lighter ? 0.35 : 0.65) : 1)
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
        }
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion, !Launch.isScreenshot else { return }
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { lighter = true }
        }
    }
}

private struct StatTile: View {
    let title: LocalizedStringKey
    let value: Int
    var systemImage: String?

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                if let systemImage {
                    Image(systemName: systemImage).foregroundStyle(.tint)
                }
                Text(title)
            }
            .font(.footnote.weight(.medium))
            .foregroundStyle(Color.textSecondary)
            Text(value, format: .number)
                .font(.digits(28, relativeTo: .title))
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.card, in: .rect(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
