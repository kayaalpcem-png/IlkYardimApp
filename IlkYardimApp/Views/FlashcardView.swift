import SwiftUI

struct FlashcardView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedCategory: String? = nil
    @State private var searchText = ""
    @State private var currentIndex = 0

    private var categories: [String] {
        var seen = Set<String>()
        return dataManager.flashcards.compactMap { card in
            guard !seen.contains(card.category) else { return nil }
            seen.insert(card.category)
            return card.category
        }
    }

    private var filteredCards: [Flashcard] {
        var cards = dataManager.flashcards
        if let cat = selectedCategory {
            cards = cards.filter { $0.category == cat }
        }
        if !searchText.isEmpty {
            let query = searchText.lowercased(with: Locale(identifier: "tr"))
            cards = cards.filter {
                $0.front.lowercased(with: Locale(identifier: "tr")).contains(query) ||
                $0.back.lowercased(with: Locale(identifier: "tr")).contains(query)
            }
        }
        return cards
    }

    private var progress: CGFloat {
        guard !dataManager.flashcards.isEmpty else { return 0 }
        return CGFloat(dataManager.knownFlashcards.count) / CGFloat(dataManager.flashcards.count)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Hap Bilgi Kartları")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Spacer()
                Text("\(dataManager.knownFlashcards.count)/\(dataManager.flashcards.count)")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(.horizontal)
            .padding(.top, 12)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.white.opacity(0.1))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.green)
                        .frame(width: geo.size.width * progress)
                        .animation(.easeInOut(duration: 0.3), value: progress)
                }
            }
            .frame(height: 6)
            .padding(.horizontal)
            .padding(.vertical, 8)

            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.white.opacity(0.5))
                TextField("Ara...", text: $searchText)
                    .foregroundStyle(.white)
                    .autocorrectionDisabled()
                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }
            }
            .padding(10)
            .background(Color.white.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    CategoryPill(title: "Tümü", isSelected: selectedCategory == nil) {
                        selectedCategory = nil
                    }
                    ForEach(categories, id: \.self) { category in
                        CategoryPill(title: category, isSelected: selectedCategory == category) {
                            selectedCategory = category
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 8)

            if filteredCards.isEmpty {
                Spacer()
                Text("Kart bulunamadı")
                    .foregroundStyle(.white.opacity(0.5))
                Spacer()
            } else {
                Text("\(min(currentIndex + 1, filteredCards.count)) / \(filteredCards.count)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(.top, 4)

                TabView(selection: $currentIndex) {
                    ForEach(Array(filteredCards.enumerated()), id: \.element.id) { index, card in
                        FlashcardCardView(card: card)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .onChange(of: currentIndex) {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
            }
        }
        .appBackground()
        .onChange(of: selectedCategory) { currentIndex = 0 }
        .onChange(of: searchText) { currentIndex = 0 }
    }
}

struct CategoryPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(isSelected ? .black : .white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? .white : .white.opacity(0.15))
                )
        }
    }
}

struct FlashcardCardView: View {
    let card: Flashcard
    @EnvironmentObject var dataManager: DataManager
    @State private var isFlipped = false

    private var isKnown: Bool { dataManager.knownFlashcards.contains(card.id) }
    private var accentColor: Color { Color(hex: card.color) }

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                cardSide(text: card.front, label: "SORU", showHint: true)
                    .opacity(isFlipped ? 0 : 1)

                cardSide(text: card.back, label: "CEVAP", showHint: false)
                    .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                    .opacity(isFlipped ? 1 : 0)
            }
            .rotation3DEffect(
                .degrees(isFlipped ? 180 : 0),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.5
            )
            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isFlipped)
            .onTapGesture {
                isFlipped.toggle()
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }

            Button {
                dataManager.toggleKnownFlashcard(card.id)
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            } label: {
                HStack {
                    Image(systemName: isKnown ? "checkmark.circle.fill" : "circle")
                    Text(isKnown ? "Öğrenildi" : "Öğrendim")
                }
                .font(.headline)
                .foregroundStyle(isKnown ? .green : .white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isKnown ? Color.green.opacity(0.2) : Color.white.opacity(0.1))
                )
            }
            .padding(.horizontal)
        }
        .padding()
    }

    private func cardSide(text: String, label: String, showHint: Bool) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text(card.icon)
                    .font(.title2)
                Text(card.category)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
                Text(label)
                    .font(.caption.bold())
                    .foregroundStyle(accentColor)
            }

            Rectangle()
                .fill(.white.opacity(0.15))
                .frame(height: 1)

            ScrollView {
                Text(text)
                    .font(.body)
                    .foregroundStyle(.white)
                    .lineSpacing(4)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            if showHint {
                Text("Cevabı görmek için dokun")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.4))
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(accentColor.opacity(0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(accentColor.opacity(0.3), lineWidth: 1)
                )
        )
    }
}
