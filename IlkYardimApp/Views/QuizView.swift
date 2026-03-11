import SwiftUI

struct QuizView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var currentIndex = 0
    @State private var showResult = false

    var body: some View {
        VStack(spacing: 0) {
            if showResult {
                ResultView(onReset: resetQuiz)
            } else {
                quizContent
            }
        }
        .appBackground()
    }

    private var quizContent: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Sınav Soruları")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Spacer()
                HStack(spacing: 12) {
                    Label("\(dataManager.quizCorrectCount)", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Label("\(dataManager.quizWrongCount)", systemImage: "xmark.circle.fill")
                        .foregroundStyle(.red)
                }
                .font(.subheadline)
            }
            .padding(.horizontal)
            .padding(.top, 12)

            Text("\(currentIndex + 1) / \(dataManager.questions.count)")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.5))
                .padding(.top, 4)

            TabView(selection: $currentIndex) {
                ForEach(Array(dataManager.questions.enumerated()), id: \.element.id) { index, question in
                    QuestionCardView(
                        question: question,
                        onAnswer: { answer in
                            handleAnswer(answer, for: question)
                        }
                    )
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            Button {
                resetQuiz()
            } label: {
                Text("Sınavı Sıfırla")
                    .font(.subheadline)
                    .foregroundStyle(.red.opacity(0.8))
            }
            .padding(.bottom, 12)
        }
    }

    private func handleAnswer(_ answer: String, for question: Question) {
        let isCorrect = answer == question.correctAnswer
        if isCorrect {
            dataManager.quizCorrectCount += 1
        } else {
            dataManager.quizWrongCount += 1
        }
        dataManager.quizAnswers[question.id] = answer

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            if currentIndex < dataManager.questions.count - 1 {
                withAnimation(.easeInOut(duration: 0.3)) {
                    currentIndex += 1
                }
            } else {
                withAnimation {
                    showResult = true
                }
            }
        }
    }

    private func resetQuiz() {
        dataManager.resetQuiz()
        currentIndex = 0
        showResult = false
    }
}

struct QuestionCardView: View {
    let question: Question
    let onAnswer: (String) -> Void
    @EnvironmentObject var dataManager: DataManager
    @State private var shakeAmount: CGFloat = 0
    @State private var correctScale: CGFloat = 1.0

    private var savedAnswer: String? { dataManager.quizAnswers[question.id] }
    private var isAnswered: Bool { savedAnswer != nil }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(question.category)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(.bottom, 4)

                Text(question.question)
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                    .padding(.bottom, 8)

                optionButton("A", question.optionA)
                optionButton("B", question.optionB)
                optionButton("C", question.optionC)
                optionButton("D", question.optionD)
            }
            .padding()
        }
    }

    private func optionButton(_ letter: String, _ text: String) -> some View {
        Button {
            guard !isAnswered else { return }
            onAnswer(letter)
            triggerAnimation(for: letter)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Text(letter)
                    .font(.headline.bold())
                    .foregroundStyle(letterColor(letter))
                    .frame(width: 28, height: 28)
                    .background(
                        Circle()
                            .fill(letterBackground(letter))
                    )
                Text(text)
                    .font(.body)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)
                Spacer()
                if isAnswered && letter == question.correctAnswer {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
                if isAnswered && letter == savedAnswer && letter != question.correctAnswer {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.red)
                }
            }
            .padding()
            .background(optionBackground(letter))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(optionBorder(letter), lineWidth: 2)
            )
            .scaleEffect(letter == question.correctAnswer && isAnswered ? correctScale : 1.0)
            .modifier(ShakeEffect(animatableData: letter == savedAnswer && letter != question.correctAnswer ? shakeAmount : 0))
        }
        .disabled(isAnswered)
    }

    private func optionBackground(_ letter: String) -> Color {
        guard isAnswered else { return Color.white.opacity(0.08) }
        if letter == question.correctAnswer { return .green.opacity(0.2) }
        if letter == savedAnswer && letter != question.correctAnswer { return .red.opacity(0.2) }
        return Color.white.opacity(0.05)
    }

    private func optionBorder(_ letter: String) -> Color {
        guard isAnswered else { return Color.white.opacity(0.1) }
        if letter == question.correctAnswer { return .green.opacity(0.6) }
        if letter == savedAnswer && letter != question.correctAnswer { return .red.opacity(0.6) }
        return .clear
    }

    private func letterColor(_ letter: String) -> Color {
        guard isAnswered else { return .white }
        if letter == question.correctAnswer { return .green }
        if letter == savedAnswer { return .red }
        return .white.opacity(0.5)
    }

    private func letterBackground(_ letter: String) -> Color {
        guard isAnswered else { return .white.opacity(0.15) }
        if letter == question.correctAnswer { return .green.opacity(0.3) }
        if letter == savedAnswer && letter != question.correctAnswer { return .red.opacity(0.3) }
        return .white.opacity(0.08)
    }

    private func triggerAnimation(for letter: String) {
        if letter == question.correctAnswer {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                correctScale = 1.08
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.3)) {
                    correctScale = 1.0
                }
            }
        } else {
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            withAnimation(.default) {
                shakeAmount = 1
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                shakeAmount = 0
            }
        }
    }
}

struct ResultView: View {
    @EnvironmentObject var dataManager: DataManager
    let onReset: () -> Void

    private var total: Int { dataManager.quizCorrectCount + dataManager.quizWrongCount }
    private var percentage: Int {
        guard total > 0 else { return 0 }
        return Int(Double(dataManager.quizCorrectCount) / Double(total) * 100)
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Text(percentage >= 70 ? "🎉" : "📚")
                .font(.system(size: 80))

            Text("Sınav Tamamlandı!")
                .font(.title.bold())
                .foregroundStyle(.white)

            Text("%\(percentage)")
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .foregroundStyle(percentage >= 70 ? .green : .orange)

            HStack(spacing: 40) {
                VStack(spacing: 4) {
                    Text("\(dataManager.quizCorrectCount)")
                        .font(.title.bold())
                        .foregroundStyle(.green)
                    Text("Doğru")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                VStack(spacing: 4) {
                    Text("\(dataManager.quizWrongCount)")
                        .font(.title.bold())
                        .foregroundStyle(.red)
                    Text("Yanlış")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .padding()
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 16))

            Spacer()

            Button(action: onReset) {
                Text("Tekrar Dene")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
    }
}
