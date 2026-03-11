import Foundation

struct Summary: Codable, Identifiable {
    let id: Int
    let icon: String
    let title: String
    let color: String
    let body: String
}
