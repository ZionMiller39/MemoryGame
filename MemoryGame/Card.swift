import SwiftUI

struct Card: Identifiable, Equatable {
    let id = UUID()

    var isFaceUp: Bool = false
    var isMatched: Bool = false

    let content: String   // emoji
    var position: CGFloat = 0
}
