import SwiftUI
import Supabase
internal import PostgREST

internal import PostgREST

struct DoctorSignupView: View {
    
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    @State private var doctorName = ""
    @State private var specialty = ""
    @State private var hospital = ""
    @State private var doctorID = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isLoading = false
    
    var body: some View {
        
        ScrollView {
            VStack(spacing: 22) {
                
                Text("Doctor Signup 👨‍⚕️")
                    .font(.largeTitle)
                    .padding(.top)
                
                TextField("Doctor Name", text: $doctorName)
                    .textFieldStyle(.roundedBorder)
                
                TextField("Specialty (e.g. Cardiology)", text: $specialty)
                    .textFieldStyle(.roundedBorder)
                
                TextField("Hospital / Clinic Name", text: $hospital)
                    .textFieldStyle(.roundedBorder)
                
                TextField("Doctor ID (DOCxxx)", text: $doctorID)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.characters)
                
                SecureField("Create Password", text: $password)
                    .textFieldStyle(.roundedBorder)
                
                SecureField("Confirm Password", text: $confirmPassword)
                    .textFieldStyle(.roundedBorder)
                
                Button(action: handleSignup) {
                    if isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        Text("Register Doctor")
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                }
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(14)
                .disabled(isLoading)
                .padding(.top, 10)
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Doctor Signup")
        .alert("Signup Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Signup Logic
    
    private func handleSignup() {
        
        let cleanName = doctorName.trimmingCharacters(in: .whitespaces)
        let cleanSpecialty = specialty.trimmingCharacters(in: .whitespaces)
        let cleanHospital = hospital.trimmingCharacters(in: .whitespaces)
        let cleanDoctorID = doctorID.trimmingCharacters(in: .whitespaces)
        
        guard !cleanName.isEmpty,
              !cleanSpecialty.isEmpty,
              !cleanHospital.isEmpty,
              !cleanDoctorID.isEmpty,
              !password.isEmpty,
              !confirmPassword.isEmpty else {
            show(error: "Please fill all fields")
            return
        }
        
        guard cleanDoctorID.hasPrefix("DOC") else {
            show(error: "Doctor ID must start with DOC")
            return
        }
        
        guard password == confirmPassword else {
            show(error: "Passwords do not match")
            return
        }
        
        isLoading = true
        
        Task {
            do {
                // ✅ Check if Doctor ID already exists in Supabase
                let response = try await SupabaseManager.shared.client
                    .from("doctors")
                    .select()
                    .eq("doctor_id", value: cleanDoctorID)
                    .execute()
                
                let existing = try JSONDecoder().decode([SupabaseDoctor].self, from: response.data)
                if !existing.isEmpty {
                    await MainActor.run {
                        isLoading = false
                        show(error: "Doctor ID already exists")
                    }
                    return
                }
                
                // ✅ Supabase Insert
                try await SupabaseManager.shared.insertDoctor(
                    name: cleanName,
                    specialization: cleanSpecialty,
                    hospital: cleanHospital,
                    doctorID: cleanDoctorID
                )
                
                await MainActor.run {
                    isLoading = false
                    dismiss()
                }
                
            } catch {
                await MainActor.run {
                    isLoading = false
                    show(error: error.localizedDescription)
                }
            }
        }
    }
    
    private func show(error: String) {
        errorMessage = error
        showError = true
    }
}

