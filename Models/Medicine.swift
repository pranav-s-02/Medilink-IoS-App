import Foundation

struct Medicine: Identifiable, Codable {
    
    let id: UUID
    
    var name: String
    var dosage: String
    var time: String
    var duration: String
    
    init(
        id: UUID = UUID(),
        name: String,
        dosage: String,
        time: String,
        duration: String
    ) {
        self.id = id
        self.name = name
        self.dosage = dosage
        self.time = time
        self.duration = duration
    }
}
