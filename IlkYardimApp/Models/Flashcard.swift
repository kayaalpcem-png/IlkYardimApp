import Foundation

struct Flashcard: Codable, Identifiable {
    let id: Int
    let category: String
    let icon: String
    let color: String
    let front: String
    let back: String
}
