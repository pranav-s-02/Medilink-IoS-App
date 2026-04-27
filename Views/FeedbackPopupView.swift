import SwiftUI

struct FeedbackPopupView: View {
    
    var task: HealthTask
    
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        
        VStack(spacing: 28) {
            
            Text("Task Completed ✅")
                .font(.title2)
            
            Text(task.title)
                .font(.headline)
                .foregroundColor(.gray)
            
            Text("How did this feel?")
                .font(.subheadline)
            
            HStack(spacing: 20) {
                feedbackButton(score: 1)
                feedbackButton(score: 2)
                feedbackButton(score: 3)
                feedbackButton(score: 4)
                feedbackButton(score: 5)
            }
            
            Spacer()
        }
        .padding()
    }
    
    private func feedbackButton(score: Int) -> some View {
        
        Button {
            appState.submitTaskFeedback(task: task, score: score)
            dismiss()
        } label: {
            
            VStack(spacing: 6) {
                Text(emoji(for: score))
                    .font(.system(size: 34))
                
                Text(label(for: score))
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
    }
    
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
    
    private func label(for score: Int) -> String {
        switch score {
        case 1: return "Bad"
        case 2: return "Okay"
        case 3: return "Neutral"
        case 4: return "Good"
        case 5: return "Excellent"
        default: return "Good"
        }
    }
}
