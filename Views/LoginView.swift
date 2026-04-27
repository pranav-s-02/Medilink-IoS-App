import SwiftUI

struct LoginView: View {
    
    @EnvironmentObject var appState: AppState
    
    enum AuthMode {
        case login, signup
    }
    
    @State private var mode: AuthMode = .login
    
    @State private var userID: String = ""
    @State private var password: String = ""
    
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isLoading = false
    
    var body: some View {
        
        ZStack {
            
            LinearGradient(
                colors: [Color.blue.opacity(0.85), Color.purple.opacity(0.85)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack {
                
                Spacer()
                
                VStack(spacing: 22) {
                    
                    Text("Medilink")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Secure Access 🔐")
                        .foregroundColor(.white.opacity(0.85))
                    
                    VStack(spacing: 18) {
                        
                        Picker("", selection: $mode) {
                            Text("Login").tag(AuthMode.login)
                            Text("Signup").tag(AuthMode.signup)
                        }
                        .pickerStyle(.segmented)
                        
                        VStack(spacing: 12) {
                            
                            TextField(dynamicPlaceholder, text: $userID)
                                .padding()
                                .background(Color.white.opacity(0.18))
                                .cornerRadius(12)
                                .foregroundColor(.white)
                                .textInputAutocapitalization(.characters)
                                .disableAutocorrection(true)
                            
                            SecureField("Password", text: $password)
                                .padding()
                                .background(Color.white.opacity(0.18))
                                .cornerRadius(12)
                                .foregroundColor(.white)
                        }
                        
                        if mode == .login {
                            
                            Button(action: handleLogin) {
                                
                                Group {
                                    if isLoading {
                                        ProgressView()
                                    } else {
                                        Text("Login")
                                            .fontWeight(.semibold)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                            }
                            .background(Color.white)
                            .foregroundColor(.blue)
                            .cornerRadius(14)
                            .disabled(isLoginDisabled)
                            
                        } else {
                            
                            VStack(spacing: 10) {
                                
                                NavigationLink {
                                    DoctorSignupView()
                                } label: {
                                    signupButton(title: "Doctor Signup 👨‍⚕️")
                                }
                                
                                NavigationLink {
                                    PatientSignupView()
                                } label: {
                                    signupButton(title: "Patient Signup 🧑‍🤝‍🧑")
                                }
                            }
                        }
                    }
                    .padding(22)
                    .background(.ultraThinMaterial)
                    .cornerRadius(26)
                    .shadow(radius: 20)
                }
                .padding()
                
                Spacer()
            }
        }
        .alert("Oops 😬", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Computed States
    
    private var isLoginDisabled: Bool {
        userID.trimmingCharacters(in: .whitespaces).isEmpty ||
        password.trimmingCharacters(in: .whitespaces).isEmpty ||
        isLoading
    }
    
    private var dynamicPlaceholder: String {
        if userID.hasPrefix("DOC") {
            return "Doctor ID (DOCxxx)"
        } else if userID.hasPrefix("PAT") {
            return "Patient ID (PATxxx)"
        } else {
            return "Enter DOCxxx / PATxxx"
        }
    }
    
    // MARK: - Signup Button
    
    private func signupButton(title: String) -> some View {
        Text(title)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .foregroundColor(.white)
            .cornerRadius(14)
            .fontWeight(.semibold)
    }
    
    // MARK: - Login Logic
    
    private func handleLogin() {
        
        let cleanID = userID.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !cleanID.isEmpty else {
            show(error: "Please enter your ID")
            return
        }
        
        isLoading = true
        
        Task {
            let success = await appState.loginWithCode(userID: cleanID)
            
            isLoading = false   // ✅ Always stop spinner
            
            if !success {
                show(error: "Invalid credentials")
            }
        }
    }
    
    private func show(error: String) {
        errorMessage = error
        showError = true
    }
}

#Preview {
    NavigationStack {
        LoginView()
            .environmentObject(AppState())
    }
}
