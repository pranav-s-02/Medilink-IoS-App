import SwiftUI

struct DoctorListView: View {
    
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        
        VStack {
            
            ////////////////////////////////////////////////////
            // EMPTY STATE
            ////////////////////////////////////////////////////
            
            if appState.doctors.isEmpty {
                
                Spacer()
                
                Image(systemName: "stethoscope")
                    .font(.system(size: 46))
                    .foregroundColor(.gray.opacity(0.6))
                    .padding(.bottom, 10)
                
                Text("No Doctor Assigned")
                    .font(.headline)
                    .foregroundColor(.gray)
                
                Text("Your doctor / hospital has not linked yet")
                    .font(.caption)
                    .foregroundColor(.gray.opacity(0.7))
                    .padding(.bottom, 20)
                
                ////////////////////////////////////////////////////
                // MOCK DATA BUTTON ✅
                ////////////////////////////////////////////////////
                
                
            } else {
                
                ////////////////////////////////////////////////////
                // DOCTOR LIST
                ////////////////////////////////////////////////////
                
                List(appState.doctors) { doctor in
                    
                    NavigationLink {
                        AppointmentBookingView(doctor: doctor)
                    } label: {
                        doctorCard(doctor)
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Doctors")
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - Doctor Card UI ✨
    //////////////////////////////////////////////////////////
    
    private func doctorCard(_ doctor: Doctor) -> some View {
        
        VStack(alignment: .leading, spacing: 8) {
            
            Text(doctor.name)
                .font(.headline)
            
            Text(doctor.specialization)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text(doctor.hospitalName)
                .font(.caption)
                .foregroundColor(.gray)
            
            HStack {
                Text("Experience: \(doctor.experience) yrs")
                Spacer()
                Text("⭐ \(doctor.rating, specifier: "%.1f")")
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    NavigationStack {
        DoctorListView()
            .environmentObject(AppState())
    }
}
