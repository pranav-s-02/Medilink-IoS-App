import SwiftUI

struct DoctorInsightsView: View {
    
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        
        NavigationStack {
            
            VStack(spacing: 20) {
                
                Text("Patient Care Insights")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                // ✅ Stats Cards
                HStack(spacing: 12) {
                    
                    InsightCard(
                        title: "Tasks",
                        value: "\(appState.tasks.count)",
                        color: .blue
                    )
                    
                    InsightCard(
                        title: "Completed",
                        value: "\(completedTasks)",
                        color: .green
                    )
                }
                
                InsightCard(
                    title: "Completion Rate",
                    value: "\(completionRate)%",
                    color: .orange
                )
                
                // ✅ Feedback Summary
                VStack(alignment: .leading, spacing: 10) {
                    
                    Text("Patient Feedback")
                        .font(.headline)
                    
                    if feedbackTasks.isEmpty {
                        
                        Text("No feedback recorded yet")
                            .foregroundColor(.gray)
                        
                    } else {
                        
                        ForEach(feedbackTasks.prefix(5)) { task in
                            
                            HStack {
                                Text(task.title)
                                Spacer()
                                Text(emoji(for: task.feedbackScore ?? 3))
                            }
                            .font(.caption)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(16)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Insights")
        }
    }
    
    // MARK: - Computed Stats
    
    private var completedTasks: Int {
        appState.tasks.filter { $0.isCompleted }.count
    }
    
    private var completionRate: Int {
        guard !appState.tasks.isEmpty else { return 0 }
        return Int((Double(completedTasks) / Double(appState.tasks.count)) * 100)
    }
    
    private var feedbackTasks: [HealthTask] {
        appState.tasks.filter { $0.feedbackScore != nil }
    }
    
    // MARK: - Emoji Helper
    
    private func emoji(for score: Int) -> String {
        switch score {
        case 1: return "😣"
        case 2: return "😕"
        case 3: return "😐"
        case 4: return "🙂"
        case 5: return "😄"
        default: return "🙂"
        }
    }
}

struct InsightCard: View {
    
    var title: String
    var value: String
    var color: Color
    
    var body: some View {
        
        VStack(spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

#Preview {
    DoctorInsightsView()
        .environmentObject(AppState())
}
