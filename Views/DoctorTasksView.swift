import SwiftUI

struct DoctorTasksView: View {
    
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        
        VStack {
            
            ////////////////////////////////////////////////////
            // EMPTY STATE
            ////////////////////////////////////////////////////
            
            if appState.tasks.isEmpty {
                
                Spacer()
                
                Image(systemName: "checklist")
                    .font(.system(size: 46))
                    .foregroundColor(.gray.opacity(0.6))
                    .padding(.bottom, 8)
                
                Text("No Tasks Created Yet")
                    .font(.title3)
                    .foregroundColor(.gray)
                
                Text("Create daily care tasks 📅")
                    .foregroundColor(.gray.opacity(0.7))
                    .padding(.bottom, 16)
                
                Spacer()
                
            } else {
                
                ////////////////////////////////////////////////////
                // TASK LIST
                ////////////////////////////////////////////////////
                
                List(appState.tasks) { task in
                    
                    VStack(alignment: .leading, spacing: 6) {
                        
                        Text(task.title)
                            .font(.headline)
                        
                        Text(task.time.formatted(date: .omitted, time: .shortened))
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        ////////////////////////////////////////////////////
                        // ✅ NEW → Show Assigned Patient
                        ////////////////////////////////////////////////////
                        
                        if let patient = appState.patients.first(where: {
                            $0.patientCode == task.assignedPatientCode
                        }) {
                            Text("Assigned to: \(patient.name)")
                                .font(.caption2)
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Daily Tasks")
    }
}

#Preview {
    NavigationStack {
        DoctorTasksView()
            .environmentObject(AppState())
    }
}
