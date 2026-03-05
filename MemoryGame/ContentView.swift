import SwiftUI

struct ContentView: View {

    @StateObject private var viewModel = CardGameViewModel()

    var body: some View {

        GeometryReader { geometry in

            ZStack {
                Color(.systemTeal).opacity(0.25).ignoresSafeArea()

                if geometry.size.width > geometry.size.height {

                    // LANDSCAPE
                    HStack {
                        cardGrid
                        controlPanel
                            .frame(width: 220)
                    }
                    .padding()

                } else {

                    // PORTRAIT
                    VStack {
                        cardGrid
                        controlPanel
                    }
                    .padding()
                }
            }
        }
    }

    // MARK: Card Grid

    private var cardGrid: some View {

        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 8) {

            ForEach(viewModel.cards) { card in
                CardView(viewModel: viewModel, card: card)
                    .padding(4)
                    .opacity(card.isMatched ? 0.4 : 1)
            }
        }
    }

    // MARK: Control Panel

    private var controlPanel: some View {

        VStack(spacing: 10) {

            HStack {

                Text("Score: \(viewModel.score)")
                    .font(.headline)

                Spacer()

                Text("Moves: \(viewModel.moves)")
                    .font(.headline)
            }

            HStack {

                Button("New Game") {
                    withAnimation(.spring()) {
                        viewModel.startNewGame()
                    }
                }

                Spacer()

                Button("Shuffle") {
                    withAnimation(.spring()) {
                        viewModel.shuffleCards()
                    }
                }
            }

            if viewModel.gameOver {

                Text("Game Over!")
                    .font(.title)
                    .foregroundStyle(.green)
            }

        }
        .padding()
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(radius: 4)
    }
}
