import SwiftUI

struct BookAppointmentView: View {
    
    @EnvironmentObject var appState: AppState
    
    // ✅ FIXED — Added hospitalName
    let doctors = [
        Doctor(
            name: "Dr. Sharma",
            specialization: "Cardiologist",
            experience: 12,
            rating: 4.7,
            hospitalName: "City Heart Clinic"
        ),
        Doctor(
            name: "Dr. Priya",
            specialization: "Dermatologist",
            experience: 8,
            rating: 4.5,
            hospitalName: "SkinCare Hospital"
        ),
        Doctor(
            name: "Dr. Khan",
            specialization: "Neurologist",
            experience: 15,
            rating: 4.9,
            hospitalName: "Neuro Specialty Center"
        )
    ]
    
    var body: some View {
        
        List(doctors) { doctor in
            
            NavigationLink {
                AppointmentBookingView(doctor: doctor)
            } label: {
                
                VStack(alignment: .leading, spacing: 6) {
                    
                    Text(doctor.name)
                        .font(.headline)
                    
                    Text(doctor.specialization)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    // ✅ NEW — Hospital Name
                    Text(doctor.hospitalName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        Text("Experience: \(doctor.experience) yrs")
                        Spacer()
                        Text("⭐ \(doctor.rating, specifier: "%.1f")")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .padding(.vertical, 5)
            }
        }
        .navigationTitle("Book Appointment")
    }
}

#Preview {
    NavigationStack {
        BookAppointmentView()
            .environmentObject(AppState())
    }
}
