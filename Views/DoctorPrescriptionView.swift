import SwiftUI

struct DoctorPrescriptionView: View {
    
    @EnvironmentObject var appState: AppState
    
    @State private var patientName = ""
    @State private var age = ""
    @State private var gender = ""
    @State private var complaints = ""
    @State private var diagnosis = ""
    
    @State private var medicines: [Medicine] = []
    
    @State private var medName = ""
    @State private var medDosage = ""
    @State private var medTime = ""
    @State private var medDuration = ""
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        
        ScrollView {
            VStack(spacing: 20) {
                
                Text("Create Prescription")
                    .font(.title)
                    .padding(.top)
                
                Group {
                    TextField("Patient Name", text: $patientName)
                    TextField("Age", text: $age)
                    TextField("Gender", text: $gender)
                    TextField("Chief Complaints", text: $complaints)
                    TextField("Diagnosis", text: $diagnosis)
                }
                .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Divider()
                
                Text("Add Medicine")
                    .font(.headline)
                
                Group {
                    TextField("Medicine Name", text: $medName)
                    TextField("Dosage", text: $medDosage)
                    TextField("Time", text: $medTime)
                    TextField("Duration", text: $medDuration)
                }
                .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button("Add Medicine 💊") {
                    addMedicine()
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
                
                Divider()
                
                Text("Medicines List")
                    .font(.headline)
                
                if medicines.isEmpty {
                    Text("No medicines added yet")
                        .foregroundColor(.gray)
                }
                
                ForEach(medicines) { med in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(med.name).font(.headline)
                        Text("Dosage: \(med.dosage)")
                        Text("Time: \(med.time)")
                        Text("Duration: \(med.duration)")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)
                }
                
                NavigationLink("Preview Prescription 🧾") {
                    
                    let previewPrescription = Prescription(
                        doctorID: appState.userID.isEmpty ? "DOC123" : appState.userID,
                        doctorName: appState.userName.isEmpty ? "Dr. Alice Smith" : appState.userName,
                        hospitalName: appState.doctors.first?.hospitalName ?? "City Hospital",
                        patientID: patientName.isEmpty ? "PAT101" : (appState.patients.first?.patientCode ?? "PAT101"),
                        patientName: patientName,
                        age: age,
                        gender: gender,
                        complaints: complaints,
                        diagnosis: diagnosis,
                        medicines: medicines
                    )
                    
                    PrescriptionPreviewView(prescription: previewPrescription)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(12)
                
                Button("Save Prescription ✅") {
                    savePrescription()
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.orange)
                .foregroundColor(.white)
                .cornerRadius(12)
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Prescription")
    }
    
    private func addMedicine() {
        
        guard !medName.isEmpty,
              !medDosage.isEmpty,
              !medTime.isEmpty,
              !medDuration.isEmpty else {
            print("Fill all medicine fields bro 😄")
            return
        }
        
        let newMed = Medicine(
            name: medName,
            dosage: medDosage,
            time: medTime,
            duration: medDuration
        )
        
        medicines.append(newMed)
        
        medName = ""
        medDosage = ""
        medTime = ""
        medDuration = ""
    }
    
    private func savePrescription() {
        
        guard !patientName.isEmpty,
              !complaints.isEmpty,
              !diagnosis.isEmpty,
              !medicines.isEmpty else {
            print("Incomplete prescription bro 😄")
            return
        }
        
        let prescription = Prescription(
            doctorID: appState.userID.isEmpty ? "DOC123" : appState.userID,
            doctorName: appState.userName.isEmpty ? "Dr. Alice Smith" : appState.userName,
            hospitalName: appState.doctors.first?.hospitalName ?? "City Hospital",
            patientID: appState.patients.first?.patientCode ?? "PAT101",
            patientName: patientName,
            age: age,
            gender: gender,
            complaints: complaints,
            diagnosis: diagnosis,
            medicines: medicines
        )
        
        appState.savePrescription(prescription)
        dismiss()
    }
}

#Preview {
    NavigationStack {
        DoctorPrescriptionView()
            .environmentObject(AppState())
    }
}
