import SwiftUI

struct AddPrescriptionView: View {
    
    let patient: Patient
    
    var body: some View {
        VStack(spacing: 20) {
            
            Text("Add Prescription 💊")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("For \(patient.name)")
                .foregroundColor(.gray)
            
            Text("Patient Code: \(patient.patientCode)")
                .foregroundColor(.secondary)
            
            Spacer()
        }
        .padding()
        .navigationTitle("Prescription")
    }
}

#Preview {
    AddPrescriptionView(
        patient: Patient(
            id: UUID(),
            name: "John Doe",
            age: 30,
            gender: "Male",
            condition: "Demo",
            notes: "",
            patientCode: "PAT101"
        )
    )
}
