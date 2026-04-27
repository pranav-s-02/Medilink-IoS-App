import SwiftUI

struct AddPatientView: View {
    
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var age = ""
    @State private var gender = "Male"
    @State private var condition = ""
    @State private var notes = ""
    
    @State private var generatedCode: String?
    @State private var showSuccess = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        
        Form {
            
            Section(header: Text("Patient Info")) {
                
                TextField("Name", text: $name)
                
                TextField("Age", text: $age)
                    .keyboardType(.numberPad)
                
                Picker("Gender", selection: $gender) {
                    Text("Male").tag("Male")
                    Text("Female").tag("Female")
                }
                
                TextField("Condition / Disease", text: $condition)
                TextField("Notes", text: $notes)
            }
            
            Section {
                Button("Generate Patient Code") {
                    Task {
                        await generatePatient()
                    }
                }
            }
            
            if let code = generatedCode {
                Section(header: Text("Generated Patient Code")) {
                    Text(code)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
            }
        }
        .navigationTitle("Add Patient")
        
        // ✅ Success Alert
        .alert("✅ Patient Added", isPresented: $showSuccess) {
            Button("OK") { dismiss() }
        } message: {
            Text("Patient saved successfully")
        }
        
        // ❌ Error Alert
        .alert("⚠️ Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Logic
    
    private func generatePatient() async {
        
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanAge = age.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !cleanName.isEmpty else {
            showError(message: "Name cannot be empty")
            return
        }
        
        guard let ageInt = Int(cleanAge), ageInt > 0 else {
            showError(message: "Enter valid age")
            return
        }
        
        let patientCode = appState.generateUniquePatientID()
        
        let newPatient = Patient(
            id: UUID(),
            name: cleanName,
            age: ageInt,
            gender: gender,
            condition: condition,
            notes: notes,
            patientCode: patientCode
        )
        
        do {
            // ✅ Insert into Supabase
            try await SupabaseManager.shared.insertPatient(newPatient)
            
            // ✅ Update UI on main thread
            await MainActor.run {
                appState.patients.append(newPatient)   // Local sync
                generatedCode = patientCode
                showSuccess = true
            }
            
        } catch {
            await MainActor.run {
                showError(message: error.localizedDescription)
            }
        }
    }
    
    private func showError(message: String) {
        errorMessage = message
        showError = true
    }
}

#Preview {
    NavigationStack {
        AddPatientView()
            .environmentObject(AppState())
    }
}
