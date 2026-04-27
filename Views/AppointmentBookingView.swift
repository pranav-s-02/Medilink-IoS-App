import SwiftUI

struct AppointmentBookingView: View {
    
    var doctor: Doctor
    
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedDate = Date()
    @State private var notes = ""
    
    @State private var showSuccessPopup = false
    @State private var isBooking = false
    
    var body: some View {
        
        ZStack {
            
            Form {
                
                Section(header: Text("Doctor")) {
                    Text(doctor.name)
                    Text(doctor.specialization)
                        .foregroundColor(.gray)
                    
                    Text(doctor.hospitalName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Section(header: Text("Select Date")) {
                    DatePicker(
                        "Appointment Date",
                        selection: $selectedDate,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }
                
                Section(header: Text("Notes")) {
                    TextField("Optional notes", text: $notes)
                }
                
                Section {
                    Button {
                        bookAppointment()
                    } label: {
                        Text(isBooking ? "Booking..." : "Confirm Appointment")
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(isBooking)
                }
            }
            .navigationTitle("Book Appointment")
            .blur(radius: showSuccessPopup ? 5 : 0)
            
            if showSuccessPopup {
                successPopup
            }
        }
        .animation(.spring(), value: showSuccessPopup)
    }
    
    private var successPopup: some View {
        VStack(spacing: 18) {
            
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 55))
                .foregroundColor(.green)
            
            Text("Appointment Confirmed 🎉")
                .font(.title3)
            
            Text(formattedDate(selectedDate))
                .font(.caption)
                .foregroundColor(.gray)
            
            Button("Done") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: 300)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(radius: 20)
    }
    
    private func bookAppointment() {
        
        guard !isBooking else { return }
        isBooking = true
        
        appState.bookAppointment(
            doctor: doctor,
            date: selectedDate,
            notes: notes
        )
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            showSuccessPopup = true
            isBooking = false
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
