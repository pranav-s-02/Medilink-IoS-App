import Foundation

struct HealthTask: Identifiable {
    
    let id = UUID()
    
    var title: String
    var time: Date
    
    // ✅ Completion State
    var isCompleted: Bool = false
    
    // ✅ Task Rules
    var isDailyRecurring: Bool
    var durationInDays: Int
    
    // ✅ Emoji Feedback (1...5)
    var feedbackScore: Int? = nil
    
    // ✅ NEW → Assigned Patient
    var assignedPatientCode: String
}
