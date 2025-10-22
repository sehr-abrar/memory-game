import SwiftUI

struct ContentView: View {
    // Each card has an emoji, and whether it's face up or matched
    struct Card: Identifiable {
        let id = UUID()
        let emoji: String
        var isFaceUp = false
        var isMatched = false
    }

    // MARK: - Game State
    @State private var cards: [Card] = []
    @State private var firstSelectedIndex: Int? = nil
    @State private var numberOfPairs = 4 // default number of pairs

    var body: some View {
        VStack {
            Text("🧠 Memory Game")
                .font(.largeTitle)
                .padding(.top)

            // Picker for number of pairs
            Picker("Number of Pairs", selection: $numberOfPairs) {
                Text("2 Pairs").tag(2)
                Text("4 Pairs").tag(4)
                Text("6 Pairs").tag(6)
                Text("10 Pairs").tag(10)
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()

            // Scrollable grid of cards
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 10) {
                    ForEach(cards) { card in
                        CardView(card: card)
                            .onTapGesture {
                                handleTap(on: card)
                            }
                    }
                }
                .padding()
            }

            // Reset button
            Button("🔁 Reset Game") {
                startNewGame()
            }
            .buttonStyle(.borderedProminent)
            .padding(.bottom)
        }
        .onAppear {
            startNewGame()
        }
    }

    // MARK: - Game Logic

    func startNewGame() {
        let emojis = ["🐶", "🐱", "🐼", "🐸", "🐰", "🐙", "🐝", "🐧", "🐢", "🦋"].shuffled()
        let selectedEmojis = Array(emojis.prefix(numberOfPairs))
        cards = (selectedEmojis + selectedEmojis).shuffled().map { Card(emoji: $0) }
        firstSelectedIndex = nil
    }

    func handleTap(on card: Card) {
        guard let index = cards.firstIndex(where: { $0.id == card.id }),
              !cards[index].isMatched,
              !cards[index].isFaceUp else { return }

        cards[index].isFaceUp = true

        if let firstIndex = firstSelectedIndex {
            // Check if two cards match
            if cards[firstIndex].emoji == cards[index].emoji {
                cards[firstIndex].isMatched = true
                cards[index].isMatched = true
            } else {
                // Flip both back down after short delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    cards[firstIndex].isFaceUp = false
                    cards[index].isFaceUp = false
                }
            }
            firstSelectedIndex = nil
        } else {
            // First card selected
            firstSelectedIndex = index
        }
    }
}

// MARK: - CardView
struct CardView: View {
    let card: ContentView.Card

    var body: some View {
        ZStack {
            if card.isMatched {
                Color.clear
            } else if card.isFaceUp {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white)
                    .shadow(radius: 3)
                Text(card.emoji)
                    .font(.largeTitle)
            } else {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.blue)
                    .shadow(radius: 3)
            }
        }
        .aspectRatio(2/3, contentMode: .fit)
        .animation(.easeInOut, value: card.isFaceUp)
    }
}

#Preview {
    ContentView()
}
