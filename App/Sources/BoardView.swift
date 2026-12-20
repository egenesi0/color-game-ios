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
                        tile(row * board.size + col, row: row, col: col)
                    }
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }

    @ViewBuilder
    private func tile(_ index: Int, row: Int, col: Int) -> some View {
        let shape = RoundedRectangle(cornerRadius: board.size <= 4 ? 16 : 10, style: .continuous)
        let fill = shape.fill(Color(board.color(at: index)))
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if highlightOdd && index == board.oddIndex {
                    shape.strokeBorder(Color.primary, lineWidth: 3)
                } else if index == tappedIndex {
                    shape.strokeBorder(Color.danger, style: StrokeStyle(lineWidth: 3, dash: [6, 4]))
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

/// Tiles shrink a little while pressed.
private struct TileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.snappy(duration: 0.12), value: configuration.isPressed)
    }
}
