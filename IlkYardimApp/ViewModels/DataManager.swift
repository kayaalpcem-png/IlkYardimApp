import SwiftUI

class DataManager: ObservableObject {
    @Published var summaries: [Summary] = []
    @Published var flashcards: [Flashcard] = []
    @Published var questions: [Question] = []

    @Published var readSummaries: Set<Int> = [] {
        didSet { saveSet(readSummaries, forKey: "readSummaries") }
    }
    @Published var knownFlashcards: Set<Int> = [] {
        didSet { saveSet(knownFlashcards, forKey: "knownFlashcards") }
    }
    @Published var quizAnswers: [Int: String] = [:] {
        didSet { saveDict(quizAnswers, forKey: "quizAnswers") }
    }
    @Published var quizCorrectCount: Int = 0 {
        didSet { UserDefaults.standard.set(quizCorrectCount, forKey: "quizCorrectCount") }
    }
    @Published var quizWrongCount: Int = 0 {
        didSet { UserDefaults.standard.set(quizWrongCount, forKey: "quizWrongCount") }
    }

    init() {
        loadData()
        loadProgress()
    }

    private func loadData() {
        summaries = loadJSON("summaries")
        flashcards = loadJSON("flashcards")
        questions = loadJSON("questions")
    }

    private func loadJSON<T: Decodable>(_ name: String) -> [T] {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let result = try? JSONDecoder().decode([T].self, from: data) else { return [] }
        return result
    }

    private func loadProgress() {
        readSummaries = loadSet(forKey: "readSummaries")
        knownFlashcards = loadSet(forKey: "knownFlashcards")
        quizAnswers = loadDict(forKey: "quizAnswers")
        quizCorrectCount = UserDefaults.standard.integer(forKey: "quizCorrectCount")
        quizWrongCount = UserDefaults.standard.integer(forKey: "quizWrongCount")
    }

    private func loadSet(forKey key: String) -> Set<Int> {
        guard let data = UserDefaults.standard.data(forKey: key),
              let set = try? JSONDecoder().decode(Set<Int>.self, from: data) else { return [] }
        return set
    }

    private func saveSet(_ set: Set<Int>, forKey key: String) {
        if let data = try? JSONEncoder().encode(set) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func loadDict(forKey key: String) -> [Int: String] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let dict = try? JSONDecoder().decode([Int: String].self, from: data) else { return [:] }
        return dict
    }

    private func saveDict(_ dict: [Int: String], forKey key: String) {
        if let data = try? JSONEncoder().encode(dict) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func toggleReadSummary(_ id: Int) {
        if readSummaries.contains(id) {
            readSummaries.remove(id)
        } else {
            readSummaries.insert(id)
        }
    }

    func toggleKnownFlashcard(_ id: Int) {
        if knownFlashcards.contains(id) {
            knownFlashcards.remove(id)
        } else {
            knownFlashcards.insert(id)
        }
    }

    func resetQuiz() {
        quizAnswers = [:]
        quizCorrectCount = 0
        quizWrongCount = 0
    }
}
