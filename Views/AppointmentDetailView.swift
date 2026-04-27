import SwiftUI

struct AppointmentDetailView: View {
    
    var appointment: Appointment
    
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        
        VStack(spacing: 25) {
            
            Text("Appointment Details")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            VStack(spacing: 15) {
                
                DetailRow(title: "Doctor", value: appointment.doctorName)
                DetailRow(title: "Patient", value: appointment.patientName)
                
                DetailRow(
                    title: "Date",
                    value: appointment.date.formatted(
                        date: .complete,
                        time: .shortened
                    )
                )
                
                DetailRow(title: "Status", value: appointment.status)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(15)
            
            Spacer()
            
            Button(role: .destructive) {
                cancelAppointment()
            } label: {
                Text("Cancel Appointment")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .navigationTitle("Details")
    }
    
    private func cancelAppointment() {
        
        if let index = appState.appointments.firstIndex(where: { $0.id == appointment.id }) {
            appState.appointments.remove(at: index)
        }
        
        dismiss()
    }
}

struct DetailRow: View {
    
    var title: String
    var value: String
    
    var body: some View {
        
        HStack {
            Text(title)
                .fontWeight(.semibold)
            
            Spacer()
            
            Text(value)
                .foregroundColor(.gray)
        }
    }
}

#Preview {
    NavigationStack {
        AppointmentDetailView(
            appointment: Appointment(
                doctorName: "Dr. Sharma",
                patientName: "Reethik",
                date: Date(),
                status: "Upcoming"
            )
        )
        .environmentObject(AppState())
    }
}
