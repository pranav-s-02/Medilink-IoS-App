import SwiftUI

struct PatientTasksView: View {
    
    @EnvironmentObject var appState: AppState
    
    @State private var showCelebration = false
    @State private var celebrationText = ""
    
    @State private var selectedTask: HealthTask?
    @State private var showFeedbackPopup = false
    
    //////////////////////////////////////////////////////////
    // ✅ Filtered Tasks (cleaner + reusable)
    //////////////////////////////////////////////////////////
    
    private var myTasks: [HealthTask] {
        appState.tasks.filter {
            $0.assignedPatientCode.lowercased()
                .trimmingCharacters(in: .whitespacesAndNewlines)
            ==
            appState.userID.lowercased()
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }
    
    var body: some View {
        
        NavigationStack {
            
            ZStack {
                
                ////////////////////////////////////////////////////
                // EMPTY STATE
                ////////////////////////////////////////////////////
                
                if myTasks.isEmpty {
                    
                    VStack(spacing: 8) {
                        Spacer()
                        
                        Text("No Tasks Assigned Yet")
                            .font(.title3)
                            .foregroundColor(.gray)
                        
                        Text("Your doctor will add tasks 👨‍⚕️")
                            .foregroundColor(.gray)
                        
                        Spacer()
                    }
                    
                } else {
                    
                    ////////////////////////////////////////////////////
                    // TASK LIST
                    ////////////////////////////////////////////////////
                    
                    List(myTasks) { task in
                        
                        VStack(alignment: .leading, spacing: 10) {
                            
                            HStack {
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    
                                    Text(task.title)
                                        .font(.headline)
                                    
                                    Text(task.time.formatted(date: .omitted, time: .shortened))
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                
                                Spacer()
                                
                                Button {
                                    handleTaskCompletion(task)
                                } label: {
                                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .font(.title2)
                                        .foregroundColor(task.isCompleted ? .green : .gray)
                                }
                                .buttonStyle(.plain)
                                .disabled(task.isCompleted)
                            }
                            
                            if let score = task.feedbackScore {
                                Text("Feedback: \(feedbackLabel(for: score)) \(emoji(for: score))")
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                }
                
                ////////////////////////////////////////////////////
                // CELEBRATION POPUP 🎉
                ////////////////////////////////////////////////////
                
                if showCelebration {
                    VStack(spacing: 10) {
                        Text("🎉")
                            .font(.system(size: 50))
                        
                        Text(celebrationText)
                            .font(.headline)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(18)
                    .shadow(radius: 12)
                    .transition(.scale)
                }
            }
            .navigationTitle("Daily Tasks")
            .sheet(isPresented: $showFeedbackPopup) {
                if let task = selectedTask {
                    FeedbackPopupView(task: task)
                        .environmentObject(appState)
                }
            }
            
            //////////////////////////////////////////////////////////
            // ✅ SAFE DEBUG HELPER (NEW – NO UI CHANGE)
            //////////////////////////////////////////////////////////
            
            .onAppear {
                print("👀 PatientTasksView Loaded")
                print("👤 Logged userID:", appState.userID)
                print("📋 Total tasks:", appState.tasks.count)
                print("✅ My tasks:", myTasks.count)
            }
        }
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - Task Completion
    //////////////////////////////////////////////////////////
    
    private func handleTaskCompletion(_ task: HealthTask) {
        
        guard !task.isCompleted else { return }
        
        appState.toggleTaskCompletion(task: task)
        
        triggerCelebration()
        
        selectedTask = task
        showFeedbackPopup = true
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - Celebration
    //////////////////////////////////////////////////////////
    
    private func triggerCelebration() {
        
        celebrationText = [
            "Great job! 👏",
            "Well done 😊",
            "Keep going 💪",
            "Nice consistency 🌟"
        ].randomElement() ?? "Well done!"
        
        withAnimation {
            showCelebration = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            withAnimation {
                showCelebration = false
            }
        }
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - Helpers
    //////////////////////////////////////////////////////////
    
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
    
    private func feedbackLabel(for score: Int) -> String {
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
