import Foundation

struct Appointment: Identifiable {
    
    let id = UUID()
    
    var doctorName: String
    var patientName: String
    var date: Date
    var status: String
}
