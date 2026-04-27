import SwiftUI

struct DoctorActionView: View {
    
    let selectedPatient: Patient
    
    var body: some View {
        
        VStack(spacing: 20) {
            
            Text(selectedPatient.name)
                .font(.title)
                .fontWeight(.bold)
            
            Text("Patient Code: \(selectedPatient.patientCode)")
                .foregroundColor(.gray)
            
            NavigationLink("Create Daily Task") {
                AddTaskView(patient: selectedPatient)
            }
            
            NavigationLink("Add Prescription") {
                AddPrescriptionView(patient: selectedPatient)
            }
            
            NavigationLink("Schedule Checkup") {
                ScheduleCheckupView(patient: selectedPatient)
            }
        }
        .navigationTitle("Doctor Actions")
    }
}
