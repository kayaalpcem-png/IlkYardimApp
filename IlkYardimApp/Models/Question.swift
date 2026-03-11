import Foundation

struct Question: Codable, Identifiable {
    let id: Int
    let category: String
    let question: String
    let optionA: String
    let optionB: String
    let optionC: String
    let optionD: String
    let correctAnswer: String
}
