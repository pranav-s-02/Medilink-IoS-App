import SwiftUI

struct PatientSignupView: View {
    
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    @State private var patientID = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    @State private var fetchedPatient: Patient?
    
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showSuccess = false
    
    var body: some View {
        
        VStack(spacing: 22) {
            
            Spacer()
            
            Text("Patient Signup 🧑‍🤝‍🧑")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Enter the Patient ID given by your doctor")
                .font(.caption)
                .foregroundColor(.gray)
            
            TextField("Enter PATxxx", text: $patientID)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.characters)
                .padding(.horizontal)
                .onChange(of: patientID) { newValue in
                    fetchPatientDetails(newValue)
                }
            
            if let patient = fetchedPatient {
                
                VStack(alignment: .leading, spacing: 6) {
                    
                    Text("Patient Found ✅")
                        .font(.headline)
                    
                    Text("Name: \(patient.name)")
                    Text("Age: \(patient.age)")
                    Text("Gender: \(patient.gender)")
                    Text("Condition: \(patient.condition)")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(14)
                .padding(.horizontal)
            }
            
            SecureField("Create Password", text: $password)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            
            SecureField("Confirm Password", text: $confirmPassword)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            
            Button {
                handleSignup()
            } label: {
                Text("Create Account")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .navigationTitle("Patient Signup")
        
        // ✅ FIX 1 – Load patients when screen opens
        .onAppear {
            Task {
                await appState.loadPatientsFromSupabase()
            }
        }
        
        .alert("Signup Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
        
        .alert("✅ Account Created", isPresented: $showSuccess) {
            Button("Login Now") {
                dismiss()
            }
        }
    }
    
    // MARK: - Fetch Patient
    
    private func fetchPatientDetails(_ id: String) {
        
        let cleanID = id.trimmingCharacters(in: .whitespacesAndNewlines)
        
        fetchedPatient = appState.patients.first {
            $0.patientCode == cleanID
        }
    }
    
    // MARK: - Signup
    
    private func handleSignup() {
        
        let cleanID = patientID.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard fetchedPatient != nil else {
            show(error: "Invalid Patient ID")
            return
        }
        
        guard !password.isEmpty else {
            show(error: "Enter password")
            return
        }
        
        guard password == confirmPassword else {
            show(error: "Passwords do not match")
            return
        }
        
        Task {
            let success = await appState.patientSignup(
                patientID: cleanID,
                password: password
            )
            
            await MainActor.run {
                if success {
                    showSuccess = true
                } else {
                    show(error: "Signup failed")
                }
            }
        }
    }
    
    private func show(error: String) {
        errorMessage = error
        showError = true
    }
}
