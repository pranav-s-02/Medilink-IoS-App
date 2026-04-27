import SwiftUI

struct MyAppointmentsView: View {
    
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        
        NavigationStack {
            
            VStack {
                
                if appState.appointments.isEmpty {
                    
                    Spacer()
                    
                    Text("No Appointments Yet")
                        .font(.title3)
                        .foregroundColor(.gray)
                    
                    Text("Book your first appointment 😉")
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                } else {
                    
                    List(appState.appointments) { appointment in
                        
                        NavigationLink {
                            AppointmentDetailView(appointment: appointment)
                        } label: {
                            
                            VStack(alignment: .leading, spacing: 6) {
                                
                                Text(appointment.doctorName)
                                    .font(.headline)
                                
                                Text(appointment.date, style: .date)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                
                                Text("Status: \(appointment.status)")
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("My Appointments")
        }
    }
}

#Preview {
    MyAppointmentsView()
        .environmentObject(AppState())
}
