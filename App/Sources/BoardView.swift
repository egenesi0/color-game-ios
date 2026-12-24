import ColorEngine
import SwiftUI

/// A square grid of tiles. `onTap` gets the tile's index, row by row.
struct BoardView: View {
    let board: Board
    var tappedIndex: Int?
    var highlightOdd = false
    var spacing: CGFloat?
    var onTap: ((Int) -> Void)?

    var body: some View {
        let gap = spacing ?? (board.size <= 4 ? 10 : 6)
        Grid(horizontalSpacing: gap, verticalSpacing: gap) {
            ForEach(0..<board.size, id: \.self) { row in
                GridRow {
                    ForEach(0..<board.size, id: \.self) { col in
                        tile(row * board.size + col, row: row, col: col, gap: gap)
                    }
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }

    @ViewBuilder
    private func tile(_ index: Int, row: Int, col: Int, gap: CGFloat) -> some View {
        let shape = TileShape(maxRadius: board.size <= 4 ? 16 : 10)
        // The marks sit in the gap around the tile, so they never cover its colour.
        let line = min(3, gap * 0.6)
        let ring = shape.inset(by: -line)
        let fill = shape.fill(Color(board.color(at: index)))
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if highlightOdd && index == board.oddIndex {
                    ring.strokeBorder(Color.primary, lineWidth: line)
                } else if index == tappedIndex {
                    ring.strokeBorder(Color.danger, style: StrokeStyle(lineWidth: line, dash: [line * 2, line * 1.3]))
                }
            }
        if let onTap {
            Button { onTap(index) } label: { fill }
                .buttonStyle(TileButtonStyle())
                .accessibilityLabel("Row \(row + 1), column \(col + 1)")
        } else {
            fill.accessibilityHidden(true)
        }
    }
}

/// A rounded square whose corners shrink with it, so tiles on a small board don't turn into circles.
private struct TileShape: InsettableShape {
    let maxRadius: CGFloat
    var inset: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let radius = min(maxRadius, min(rect.width, rect.height) * 0.26)
        return Path(roundedRect: rect.insetBy(dx: inset, dy: inset), cornerRadius: max(0, radius - inset),
                    style: .continuous)
    }

    func inset(by amount: CGFloat) -> TileShape {
        TileShape(maxRadius: maxRadius, inset: inset + amount)
    }
}

/// Tiles shrink a little while pressed.
private struct TileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.snappy(duration: 0.12), value: configuration.isPressed)
    }
}
