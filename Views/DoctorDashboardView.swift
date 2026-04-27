import SwiftUI

struct DoctorDashboardView: View {
    
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        
        NavigationStack {
            
            ScrollView {
                
                VStack(spacing: 24) {
                    
                    // MARK: - Header
                    
                    VStack(spacing: 6) {
                        Text("Welcome")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        
                        Text("Dr. \(appState.userName)")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Doctor Dashboard")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    
                    // MARK: - Mock Data Button ✅ NEW
                    
                    Button {
                        appState.loadGlobalMockData()
                    } label: {
                        Text("Load Mock Data 🚀")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(14)
                            .shadow(color: .green.opacity(0.3), radius: 5, x: 0, y: 3)
                    }
                    
                    // MARK: - Main Actions
                    
                    VStack(spacing: 14) {
                        
                        dashboardButton("Add Patient") {
                            AddPatientView()
                        }
                        
                        dashboardButton("View Patients") {
                            ViewPatientsView()
                        }
                        
                        dashboardButton("Create Daily Task") {
                            PatientSelectionView()
                        }
                        
                        dashboardButton("View Daily Tasks") {
                            DoctorTasksView()
                        }
                        
                        dashboardButton("Add Prescription 💊") {
                            DoctorPrescriptionView()
                        }
                        
                        dashboardButton("Schedule Checkup 📅") {
                            SetCheckupView()
                        }
                        
                        dashboardButton("Insights 📊") {
                            DoctorInsightsView()
                        }
                        
                        dashboardButton("Patient Messages 💬") {
                            ChatView()
                        }
                        
                        dashboardButton("Reports") {
                            Text("Reports (Mocked)")
                        }
                    }
                    
                    // MARK: - Logout
                    
                    Button("Logout") {
                        appState.logout()
                    }
                    .foregroundColor(.red)
                    .padding(.top, 10)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Medilink")
        }
    }
    
    // MARK: - Reusable Button (UI ONLY – Safe)
    
    private func dashboardButton<Destination: View>(
        _ title: String,
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        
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

#Preview {
    DoctorDashboardView()
        .environmentObject(AppState())
}
