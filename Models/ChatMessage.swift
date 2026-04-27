import Foundation

struct ChatMessage: Identifiable {
    let id = UUID()
    let sender: UserRole   // .doctor / .patient
    let text: String
    let timestamp: Date
}
