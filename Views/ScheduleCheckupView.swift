import SwiftUI

struct ScheduleCheckupView: View {
    
    let patient: Patient
    
    @State private var selectedDate = Date()
    
    var body: some View {
        VStack(spacing: 20) {
            
            Text("Schedule Checkup 📅")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("For \(patient.name)")
                .foregroundColor(.gray)
            
            DatePicker(
                "Select Date",
                selection: $selectedDate,
                displayedComponents: .date
            )
            .padding()
            
            Spacer()
        }
        .padding()
        .navigationTitle("Checkup")
    }
}

#Preview {
    ScheduleCheckupView(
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
