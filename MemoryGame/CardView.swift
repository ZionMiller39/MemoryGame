import SwiftUI

struct CardView: View {
    // observes game changes
    @ObservedObject var viewModel: CardGameViewModel

    // identifies THIS specific card
    let card: Card

    // drag tracking
    @State private var dragAmount: CGSize = .zero

    // rotation gesture tracking
    @State private var accumulatedRotation: Angle = .zero
    @GestureState private var gestureRotation: Angle = .zero

    var body: some View {
        ZStack {
            cardBack
                .opacity(card.isFaceUp ? 0 : 1)

            // rotate the front 180 so it reads correctly when the whole card flips
            cardFront
                .opacity(card.isFaceUp ? 1 : 0)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        // 3D flip of the whole card
        .rotation3DEffect(
            .degrees(card.isFaceUp ? 180 : 0),
            axis: (x: 0, y: 1, z: 0)
        )
        .animation(.easeInOut(duration: 0.45), value: card.isFaceUp)

        // size + styling
        .aspectRatio(2/3, contentMode: .fit)
        .shadow(radius: 3)

        // matched appearance (semi-transparent)
        .opacity(card.isMatched ? 0.4 : 1.0)

        // drag + snap back
        .offset(dragAmount)
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragAmount = value.translation
                }
                .onEnded { _ in
                    withAnimation(.spring()) {
                        dragAmount = .zero
                    }
                }
        )

        // rotation gesture (two fingers)
        .rotationEffect(accumulatedRotation + gestureRotation)
        .highPriorityGesture(
            RotationGesture()
                .updating($gestureRotation) { value, state, _ in
                    state = value
                    dragAmount = .zero              // ✅ stop “drag drifting” during rotate
                }
                .onEnded { value in
                    accumulatedRotation += value
                    withAnimation(.spring()) {
                        dragAmount = .zero          // ✅ snap back after rotate too
                    }
                }
        )
        // double tap to select/flip
        .onTapGesture(count: 2) {
            withAnimation(.easeInOut(duration: 0.45)) {
                viewModel.select(card)
            }
        }
    }

    // MARK: - Card Front
    private var cardFront: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(.white)
            .overlay(
                Text(card.content)
                    .font(.largeTitle)
            )
            .shadow(radius: 1)
    }

    // MARK: - Card Back
    private var cardBack: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(Color.blue)
            .overlay(
                Stripes()
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .opacity(0.35)
            )
            .shadow(radius: 1)
    }
}

// MARK: - Striped Pattern
private struct Stripes: View {
    var body: some View {
        GeometryReader { geo in
            Path { path in
                let w = geo.size.width
                let h = geo.size.height
                let spacing: CGFloat = 10

                var x: CGFloat = -h
                while x < w + h {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x + h, y: h))
                    x += spacing
                }
            }
            .stroke(.white, lineWidth: 2)
        }
    }
}
