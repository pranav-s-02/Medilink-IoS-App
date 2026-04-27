import SwiftUI

struct ViewPatientsView: View {
    
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        
        NavigationStack {
            
            VStack {
                
                if appState.patients.isEmpty {
                    
                    Spacer()
                    
                    Text("No Patients Added Yet")
                        .font(.title3)
                        .foregroundColor(.gray)
                    
                    Text("Add your first patient 👨‍⚕️")
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                } else {
                    
                    List(appState.patients) { patient in
                        
                        // ✅ Navigation added (as in pic)
                        NavigationLink {
                            PatientInsightsView(patient: patient)
                        } label: {
                            
                            VStack(alignment: .leading, spacing: 6) {
                                
                                Text(patient.name)
                                    .font(.headline)
                                
                                Text("\(patient.gender), Age \(patient.age)")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                
                                Text("Condition: \(patient.condition)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Text("Code: \(patient.patientCode)")
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("Patients")
        }
    }
}

#Preview {
    ViewPatientsView()
        .environmentObject(AppState())
}
