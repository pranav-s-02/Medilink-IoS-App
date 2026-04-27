import SwiftUI

struct RootView: View {
    
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        
        Group {
            if appState.isLoggedIn {
                
                switch appState.userRole {
                case .doctor:
                    DoctorDashboardView()
                case .patient:
                    PatientDashboardView()
                }
                
            } else {
                LoginView()
            }
        }
    }
}

#Preview {
    RootView()
        .environmentObject(AppState())
}
