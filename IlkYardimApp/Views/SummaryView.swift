import SwiftUI

struct SummaryView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var currentIndex = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Konu Özetleri")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Spacer()
                Text("\(dataManager.readSummaries.count)/\(dataManager.summaries.count)")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(.horizontal)
            .padding(.top, 12)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(0..<dataManager.summaries.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentIndex ? .white : .white.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 8)

            TabView(selection: $currentIndex) {
                ForEach(Array(dataManager.summaries.enumerated()), id: \.element.id) { index, summary in
                    SummaryCardView(summary: summary)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .onChange(of: currentIndex) {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
        }
        .appBackground()
    }
}

struct SummaryCardView: View {
    let summary: Summary
    @EnvironmentObject var dataManager: DataManager

    private var isRead: Bool { dataManager.readSummaries.contains(summary.id) }
    private var accentColor: Color { Color(hex: summary.color) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    Text(summary.icon)
                        .font(.system(size: 40))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(summary.title)
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                        Text("Konu \(summary.id) / 15")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    Spacer()
                }
                .padding()
                .background(accentColor.opacity(0.2))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Text(summary.body)
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.9))
                    .lineSpacing(6)

                Button {
                    dataManager.toggleReadSummary(summary.id)
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                } label: {
                    HStack {
                        Image(systemName: isRead ? "checkmark.circle.fill" : "circle")
                        Text(isRead ? "Okundu" : "Okudum olarak işaretle")
                    }
                    .font(.headline)
                    .foregroundStyle(isRead ? .green : .white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isRead ? Color.green.opacity(0.2) : Color.white.opacity(0.1))
                    )
                }
                .padding(.top, 8)
            }
            .padding()
        }
    }
}
