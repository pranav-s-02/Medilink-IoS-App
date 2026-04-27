import Foundation

struct Patient: Identifiable, Codable {
    
    let id: UUID
    
    var name: String
    var age: Int
    var gender: String
    var condition: String
    var notes: String
    
    var patientCode: String   // UI name
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case age
        case gender
        case condition
        case notes
        
        case patientCode = "patient_id"   // ✅ Supabase mapping
    }
}
