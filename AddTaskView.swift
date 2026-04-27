import SwiftUI

struct AddTaskView: View {
    
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    let patient: Patient   // ✅ Selected patient
    
    @State private var title: String = ""
    @State private var selectedTime: Date = Date()
    @State private var durationInDays: Int = 1
    
    var body: some View {
        
        Form {
            
            ////////////////////////////////////////////////////////
            // MARK: - Patient Info 👤
            ////////////////////////////////////////////////////////
            
            Section(header: Text("Assigning To")) {
                
                Text(patient.name)
                
                Text("Code: \(patient.patientCode)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            ////////////////////////////////////////////////////////
            // MARK: - Task Details ✅
            ////////////////////////////////////////////////////////
            
            Section(header: Text("Task Details")) {
                
                TextField("Task Title", text: $title)
                
                DatePicker(
                    "Select Time",
                    selection: $selectedTime,
                    displayedComponents: .hourAndMinute
                )
                
                Stepper(
                    "Duration: \(durationInDays) day(s)",
                    value: $durationInDays,
                    in: 1...30
                )
            }
            
            ////////////////////////////////////////////////////////
            // MARK: - Add Button 🚀
            ////////////////////////////////////////////////////////
            
            Section {
                
                Button("Add Task ✅") {
                    
                    let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                    
                    guard !cleanTitle.isEmpty else {
                        print("Enter task title bro 😄")
                        return
                    }
                    
                    appState.addTask(
                        title: cleanTitle,
                        time: selectedTime,
                        durationInDays: durationInDays,
                        for: patient   // ✅ CRITICAL
                    )
                    
                    dismiss()
                }
            }
        }
        .navigationTitle("Add Task")
    }
}

#Preview {
    NavigationStack {
        AddTaskView(
            patient: Patient(
                id: UUID(),
                name: "Preview Patient",
                age: 25,
                gender: "Male",
                condition: "Test",
                notes: "",
                patientCode: "PAT999"
            )
        )
        .environmentObject(AppState())
    }
}
