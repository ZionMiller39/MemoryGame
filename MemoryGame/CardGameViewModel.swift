import SwiftUI
import Combine

final class CardGameViewModel: ObservableObject {

    // MARK: Game State
    @Published var cards: [Card] = []
    @Published var moves: Int = 0
    @Published var score: Int = 0
    @Published var gameOver: Bool = false

    private var firstSelectedIndex: Int? = nil

    // MARK: Init
    init() {
        startNewGame()
    }

    // MARK: Start New Game
    func startNewGame() {
        let emojis = ["🐶","🐱","🐭","🐹"]

        cards = (emojis + emojis).map { Card(content: $0) }
        cards.shuffle()

        moves = 0
        score = 0
        gameOver = false
        firstSelectedIndex = nil
    }

    // MARK: Shuffle
    func shuffleCards() {
        cards.shuffle()
    }

    // MARK: Card Selection
    func select(_ card: Card) {
        guard let index = cards.firstIndex(where: { $0.id == card.id }) else { return }
        guard cards[index].isMatched == false else { return }
        guard cards[index].isFaceUp == false else { return }

        let faceUpUnmatched = cards.indices.filter { cards[$0].isFaceUp && !cards[$0].isMatched }

        if faceUpUnmatched.count == 2 {
            for i in faceUpUnmatched {
                cards[i].isFaceUp = false
            }
            firstSelectedIndex = nil
        }

        cards[index].isFaceUp = true

        if let first = firstSelectedIndex {

            moves += 1

            if cards[first].content == cards[index].content {
                cards[first].isMatched = true
                cards[index].isMatched = true
                score += 2

                if cards.allSatisfy({ $0.isMatched }) {
                    gameOver = true
                }

            } else {
                if score > 0 { score -= 1 }
            }

            firstSelectedIndex = nil

        } else {
            firstSelectedIndex = index
        }
    }
}
