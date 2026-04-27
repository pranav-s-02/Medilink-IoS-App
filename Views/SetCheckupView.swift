import SwiftUI

struct SetCheckupView: View {
    
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss   // ✅ NEW
    
    @State private var selectedDate = Date()
    
    // ✅ NEW
    @State private var showSuccess = false
    
    var body: some View {
        
        Form {
            
            Section(header: Text("Next Checkup Date")) {
                
                DatePicker(
                    "Select Date",
                    selection: $selectedDate,
                    displayedComponents: .date
                )
            }
            
            Section {
                Button("Set Checkup 📅") {
                    
                    appState.setNextCheckup(date: selectedDate)
                    
                    showSuccess = true   // ✅ Feedback
                }
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Schedule Checkup")
        
        // ✅ Success Alert
        
        .alert("✅ Checkup Scheduled", isPresented: $showSuccess) {
            Button("OK") {
                dismiss()   // ✅ Auto close screen
            }
        } message: {
            Text("Patient’s next visit has been scheduled.")
        }
    }
}

#Preview {
    SetCheckupView()
        .environmentObject(AppState())
}
