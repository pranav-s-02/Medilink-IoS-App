import Foundation

struct Prescription: Identifiable {
    
    let id = UUID()
    
    var doctorID: String
    var doctorName: String
    var hospitalName: String
    
    var patientID: String
    var patientName: String
    
    var age: String
    var gender: String
    
    var complaints: String
    var diagnosis: String
    
    var medicines: [Medicine]
    
    var date: Date = Date()
}
