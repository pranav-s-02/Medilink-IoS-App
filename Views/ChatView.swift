import SwiftUI

struct ChatView: View {
    
    @EnvironmentObject var appState: AppState
    @State private var newMessage = ""
    
    var body: some View {
        
        VStack(spacing: 0) {
            
            // MARK: - Header 🔥
            headerView
            
            Divider()
            
            // MARK: - Messages
            
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 14) {
                        
                        if filteredMessages.isEmpty {
                            
                            VStack(spacing: 10) {
                                Text("No Messages Yet")
                                    .font(.headline)
                                    .foregroundColor(.gray)
                                
                                Text("Start the conversation 💬")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .padding(.top, 40)
                        }
                        
                        ForEach(filteredMessages) { message in
                            messageRow(message)
                                .id(message.id)
                        }
                    }
                    .padding()
                }
                .onChange(of: filteredMessages.count) { _ in
                    scrollToBottom(proxy)
                }
            }
            
            Divider()
            
            // MARK: - Input Bar
            
            HStack(spacing: 10) {
                
                TextField("Type message...", text: $newMessage)
                    .textFieldStyle(.roundedBorder)
                
                Button {
                    send()
                } label: {
                    Image(systemName: "paperplane.fill")
                }
                .buttonStyle(.borderedProminent)
                .disabled(newMessage.trimmingCharacters(in: .whitespaces).isEmpty || !chatAllowed)
            }
            .padding()
            .background(Color(.systemBackground))
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Header View ✅ ENHANCED
    
    private var headerView: some View {
        
        HStack(spacing: 12) {
            
            Image(systemName: appState.userRole == .doctor ? "person.fill" : "stethoscope")
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 38, height: 38)
                .background(Color.blue.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                
                Text(chatTitle)
                    .font(.headline)
                
                Text(chatSubtitle)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGroupedBackground))
    }
    
    private var chatTitle: String {
        appState.userRole == .doctor
        ? "Patient Chat"
        : "Doctor Chat"
    }
    
    private var chatSubtitle: String {
        
        if appState.userRole == .doctor {
            return appState.patients.first?.name ?? "No Patient"
        } else {
            if let doctor = appState.doctors.first {
                return "\(doctor.name) • \(doctor.specialization)"
            }
            return "No Doctor Assigned"
        }
    }
    
    // MARK: - Filter Messages ✅ FUTURE SAFE
    
    private var filteredMessages: [ChatMessage] {
        appState.chatMessages
    }
    
    // MARK: - Chat Permission 🔒
    
    private var chatAllowed: Bool {
        
        if appState.userRole == .patient {
            return appState.isRegisteredPatient
        }
        
        return true
    }
    
    // MARK: - Message Row
    
    private func messageRow(_ message: ChatMessage) -> some View {
        
        HStack {
            
            if message.sender == appState.userRole {
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                
                Text(message.text)
                    .padding(12)
                    .background(bubbleColor(for: message))
                    .cornerRadius(16)
                
                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            
            if message.sender != appState.userRole {
                Spacer()
            }
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
    
    private func bubbleColor(for message: ChatMessage) -> Color {
        message.sender == appState.userRole
        ? Color.blue.opacity(0.2)
        : Color.gray.opacity(0.2)
    }
    
    // MARK: - Send Logic
    
    private func send() {
        appState.sendMessage(newMessage, from: appState.userRole)
        newMessage = ""
    }
    
    // MARK: - Auto Scroll
    
    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        if let last = filteredMessages.last {
            withAnimation {
                proxy.scrollTo(last.id, anchor: .bottom)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ChatView()
            .environmentObject(AppState())
    }
}
