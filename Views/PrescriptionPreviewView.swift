import SwiftUI

struct PrescriptionPreviewView: View {
    
    let prescription: Prescription
    
    var body: some View {
        
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                
                Text("Prescription Preview 🧾")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Divider()
                
                Group {
                    Text("Doctor")
                        .font(.headline)
                    Text(prescription.doctorName)
                    
                    Text("Patient")
                        .font(.headline)
                    Text(prescription.patientName)
                    
                    Text("Diagnosis")
                        .font(.headline)
                    Text(prescription.diagnosis.isEmpty ? "Not specified" : prescription.diagnosis)
                }
                
                Divider()
                
                Text("Medicines")
                    .font(.headline)
                
                ForEach(prescription.medicines) { med in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(med.name)
                            .fontWeight(.semibold)
                        Text("Dosage: \(med.dosage)")
                        Text("Time: \(med.time)")
                        Text("Duration: \(med.duration)")
                    }
                    .font(.caption)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.blue.opacity(0.08))
                    .cornerRadius(12)
                }
            }
            .padding()
        }
        .navigationTitle("Preview")
    }
}
