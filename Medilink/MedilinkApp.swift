import SwiftUI

@main
struct MedilinkApp: App {
    
    @StateObject var appState = AppState()
    
    init() {
        NotificationManager.shared.requestPermission()
        
        HealthKitManager.shared.requestAuthorization { success in
            print("HealthKit Ready:", success)
        }
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {          // ✅ THIS WAS MISSING
                RootView()
            }
            .environmentObject(appState)
        }
    }
}
