import Foundation

struct Doctor: Identifiable {
    
    let id = UUID()
    
    var name: String
    var specialization: String
    var experience: Int
    var rating: Double
    var hospitalName: String   // ✅ REQUIRED (used in signup)
}
