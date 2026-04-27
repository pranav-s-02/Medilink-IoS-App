import SwiftUI

struct PatientDashboardView: View {
    
    @EnvironmentObject var appState: AppState
    @State private var isCalling = false   // ✅ kept same
    
    var body: some View {
        
        NavigationStack {
            
            ScrollView {
                VStack(spacing: 24) {
                    
                    // MARK: - Header
                    
                    VStack(spacing: 4) {
                        Text("Welcome")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        
                        Text(appState.userName)
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Patient Dashboard")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    
                    // MARK: - Steps Card 👣
                    
                    VStack(spacing: 14) {
                        
                        Text("Today's Steps")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Text("\(appState.stepCount)")
                            .font(.system(size: 44, weight: .bold))
                            .foregroundColor(.blue)
                        
                        Text(appState.stepInsightMessage)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                        
                        Button {
                            appState.addSteps()
                        } label: {
                            Label("Add Mock Steps", systemImage: "figure.walk")
                                .frame(maxWidth: .infinity)
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemBackground))
                    .cornerRadius(22)
                    .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)
                    
                    // MARK: - Reminder Card 📲  ✅ UPDATED
                    
                    VStack(spacing: 12) {
                        
                        Text("Need a Reminder?")
                            .font(.headline)
                        
                        Button {
                            sendWhatsAppReminder()
                        } label: {
                            HStack {
                                Image(systemName: "message.fill")
                                Text(isCalling ? "Sending..." : "WhatsApp Reminder")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [Color.green, Color.teal],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .disabled(isCalling)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemBackground))
                    .cornerRadius(22)
                    .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)
                    
                    // MARK: - Navigation Buttons
                    
                    VStack(spacing: 14) {
                        
                        DashboardNavLink(title: "My Healthcare Tasks ✅") {
                            PatientTasksView()
                        }
                        
                        DashboardNavLink(title: "Prescriptions 💊") {
                            PatientPrescriptionView()
                        }
                        
                        DashboardNavLink(title: "Next Checkup 📅") {
                            PatientCheckupView()
                        }
                        
                        DashboardNavLink(title: "Chat with Doctor 💬") {
                            ChatView()
                        }
                    }
                    
                    // MARK: - Reset Steps
                    
                    Button("Reset Mock Steps 🔄") {
                        appState.resetSteps()
                    }
                    .foregroundColor(.orange)
                    
                    // MARK: - Logout
                    
                    Button("Logout") {
                        appState.logout()
                    }
                    .foregroundColor(.red)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Medilink")
        }
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - WhatsApp Trigger ✅ NEW
    //////////////////////////////////////////////////////////
    
    private func sendWhatsAppReminder() {
        
        isCalling = true
        
        let englishMessage = "Hello \(appState.userName), this is your medication reminder 💊"
        
        let tamilMessage = "வணக்கம் \(appState.userName), உங்கள் மருந்து நினைவூட்டல் 💊"
        
        let combinedMessage = "\(englishMessage)\n\n\(tamilMessage)"
        
        TwilioManager.shared.sendWhatsApp(
            to: "+919363712107",   // 👈 patient number
            message: combinedMessage
        )
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isCalling = false
        }
    }
}

//////////////////////////////////////////////////////////
// MARK: - Reusable Navigation Button
//////////////////////////////////////////////////////////

struct DashboardNavLink<Destination: View>: View {
    
    var title: String
    var destination: () -> Destination
    
    var body: some View {
        NavigationLink {
            destination()
        } label: {
            Text(title)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(14)
                .shadow(color: .blue.opacity(0.25), radius: 5, x: 0, y: 3)
        }
    }
}
