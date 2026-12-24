import SwiftUI

struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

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

            // Centred, and scrolls when large text makes it taller than the screen.
            ScrollView {
                VStack(spacing: 28) {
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

                    stats
                }
                .frame(maxWidth: .infinity)
            }
            .defaultScrollAnchor(.center, for: .alignment)
            .scrollBounceBehavior(.basedOnSize)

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

    /// Three tiles side by side, or one per row at the accessibility text sizes.
    private var stats: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            StatTile(title: "Best", value: model.stats.best, systemImage: "trophy.fill")
            StatTile(title: "Played", value: model.stats.played)
            StatTile(title: "Average", value: model.stats.average)
        }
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
                            .fill(color(row * 4 + col))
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

    /// Mixed with white rather than faded, so the odd tile is lighter in dark mode too.
    private func color(_ index: Int) -> Color {
        let color = Deco.color(index)
        return index == Deco.oddIndex ? color.mix(with: .white, by: lighter ? 0.75 : 0.4) : color
    }
}

private struct StatTile: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: LocalizedStringKey
    let value: Int
    var systemImage: String?

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                HStack(spacing: 12) {
                    label
                    Spacer(minLength: 0)
                    number.font(.system(.title, design: .rounded, weight: .bold).monospacedDigit())
                }
                .padding(.horizontal, 16)
            } else {
                VStack(spacing: 4) {
                    label
                    number.font(.digits(28, relativeTo: .title))
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.card, in: .rect(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var label: some View {
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage).foregroundStyle(.tint)
            }
            Text(title)
        }
        .font(.footnote.weight(.medium))
        .foregroundStyle(Color.textSecondary)
    }

    private var number: some View {
        Text(value, format: .number)
            .contentTransition(.numericText())
    }
}
