import SwiftUI

struct PatientCheckupView: View {
    
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        
        NavigationStack {
            
            VStack(spacing: 24) {
                
                if let date = appState.nextCheckupDate {
                    
                    VStack(spacing: 6) {
                        Text("Next Checkup")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Scheduled by your doctor")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    VStack(spacing: 12) {
                        
                        Image(systemName: "calendar.circle.fill")
                            .font(.system(size: 46))
                            .foregroundColor(.blue)
                        
                        Text(date.formatted(date: .long, time: .omitted))
                            .font(.title3)
                            .fontWeight(.semibold)
                        
                        Text(countdownText(for: date))
                            .font(.headline)
                            .foregroundColor(countdownColor(for: date))
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(22)
                    .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)
                    
                    Text(checkupMessage(for: date))
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                } else {
                    
                    Spacer()
                    
                    VStack(spacing: 10) {
                        
                        Image(systemName: "calendar.badge.exclamationmark")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        
                        Text("No Checkup Scheduled")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Text("Your doctor will set your next visit 📅")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                }
            }
            .padding()
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Checkup 📅")
        }
    }
    
    private func countdownText(for date: Date) -> String {
        
        let days = Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: Date()),
            to: Calendar.current.startOfDay(for: date)
        ).day ?? 0
        
        switch days {
        case ..<0:
            return "Completed"
        case 0:
            return "Today 🚨"
        case 1:
            return "Tomorrow ⏰"
        default:
            return "\(days) days left"
        }
    }
    
    private func countdownColor(for date: Date) -> Color {
        
        let days = Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: Date()),
            to: Calendar.current.startOfDay(for: date)
        ).day ?? 0
        
        if days <= 1 {
            return .red
        } else if days <= 3 {
            return .orange
        } else {
            return .green
        }
    }
    
    private func checkupMessage(for date: Date) -> String {
        
        let days = Calendar.current.dateComponents(
            [.day],
            from: Date(),
            to: date
        ).day ?? 0
        
        if days <= 0 {
            return "Please attend your consultation today."
        } else if days <= 2 {
            return "Your visit is approaching soon. Stay prepared."
        } else {
            return "Continue following your care plan consistently."
        }
    }
}

#Preview {
    PatientCheckupView()
        .environmentObject(AppState())
}
