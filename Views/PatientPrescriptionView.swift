import SwiftUI

struct PatientPrescriptionView: View {
    
    @EnvironmentObject var appState: AppState
    
    @State private var pdfURL: URL?
    @State private var showShareSheet = false
    @State private var selectedPrescription: Prescription?
    
    var body: some View {
        
        let myPrescriptions = appState.prescriptions.filter {
            $0.patientID.lowercased()
                .trimmingCharacters(in: .whitespacesAndNewlines)
            ==
            appState.userID.lowercased()
        }
        
        ScrollView {
            VStack(spacing: 22) {
                
                Text("PRESCRIPTIONS")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                if myPrescriptions.isEmpty {
                    
                    VStack(spacing: 10) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        
                        Text("No Prescriptions Available")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Text("Your doctor will add prescriptions 💊")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 60)
                    
                } else {
                    
                    ForEach(myPrescriptions) { prescription in
                        
                        VStack(spacing: 18) {
                            
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Patient Details")
                                    .font(.headline)
                                
                                Text(prescription.patientName)
                                    .fontWeight(.semibold)
                                
                                Text("\(safe(prescription.age)) / \(safe(prescription.gender))")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Divider()
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Diagnosis")
                                    .font(.headline)
                                
                                Text(safe(prescription.diagnosis))
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            
                            VStack(alignment: .leading, spacing: 10) {
                                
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
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding()
                                    .background(Color.blue.opacity(0.08))
                                    .cornerRadius(12)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Divider()
                            
                            Button {
                                exportPDF(prescription)
                            } label: {
                                Label("Export as PDF", systemImage: "doc.richtext")
                                    .frame(maxWidth: .infinity)
                            }
                            .padding()
                            .background(Color.red)
                            .foregroundColor(.white)
                            .cornerRadius(14)
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Prescriptions 💊")
        
        .sheet(isPresented: $showShareSheet) {
            if let pdfURL {
                ShareSheet(activityItems: [pdfURL])
            }
        }
    }
    
    private func exportPDF(_ prescription: Prescription) {
        
        guard !prescription.medicines.isEmpty else {
            print("❌ No medicines to export")
            return
        }
        
        pdfURL = PDFGenerator.generatePrescriptionPDF(
            patientName: prescription.patientName,
            age: prescription.age,
            gender: prescription.gender,
            diagnosis: prescription.diagnosis,
            medicines: prescription.medicines
        )
        
        if pdfURL != nil {
            showShareSheet = true
            print("✅ PDF Ready")
        } else {
            print("❌ PDF generation failed")
        }
    }
    
    private func safe(_ value: String) -> String {
        value.isEmpty ? "Not specified" : value
    }
}
