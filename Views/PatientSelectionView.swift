import SwiftUI

struct PatientSelectionView: View {
    
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        
        List(appState.patients) { patient in
            
            VStack(alignment: .leading, spacing: 8) {
                
                // ✅ Existing Navigation (keep)
                NavigationLink {
                    DoctorActionView(selectedPatient: patient)
                } label: {
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(patient.name)
                            .font(.headline)
                        
                        Text("Code: \(patient.patientCode)")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                // ✅ NEW Doctor Quick Actions 🔥
                HStack(spacing: 12) {
                    
                    NavigationLink {
                        AddTaskView(patient: patient)
                    } label: {
                        Text("Add Task ✅")
                            .font(.caption)
                            .padding(6)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                    }
                    
                    NavigationLink {
                        AddPrescriptionView(patient: patient)
                    } label: {
                        Text("Prescription 💊")
                            .font(.caption)
                            .padding(6)
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(8)
                    }
                    
                    NavigationLink {
                        ScheduleCheckupView(patient: patient)
                    } label: {
                        Text("Checkup 📅")
                            .font(.caption)
                            .padding(6)
                            .background(Color.orange.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            }
            .padding(.vertical, 4)
        }
        .navigationTitle("Select Patient")
    }
}
