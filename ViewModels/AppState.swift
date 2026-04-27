import Foundation
import SwiftUI
import Combine
import Supabase

@MainActor
class AppState: ObservableObject {
    
    //////////////////////////////////////////////////////////
    // MARK: - Auth State 🔐
    //////////////////////////////////////////////////////////
    
    @Published var isLoggedIn = false
    @Published var userRole: UserRole = .patient
    @Published var userName = ""
    @Published var userID = ""
    
    //////////////////////////////////////////////////////////
    // MARK: - Local Stores 📦
    //////////////////////////////////////////////////////////
    
    @Published var appointments: [Appointment] = []
    @Published var patients: [Patient] = []
    @Published var tasks: [HealthTask] = []
    @Published var prescriptions: [Prescription] = []
    @Published var chatMessages: [ChatMessage] = []
    @Published var doctors: [Doctor] = []
    
    //////////////////////////////////////////////////////////
    // MARK: - Health Tracking 👣
    //////////////////////////////////////////////////////////
    
    @Published var stepCount = 0
    @Published var nextCheckupDate: Date? = nil
    
    //////////////////////////////////////////////////////////
    // MARK: - STEP INSIGHT 👣
    //////////////////////////////////////////////////////////
    
    var stepInsightMessage: String {
        stepCount > 2000
        ? "You walked more than recommended today. Please take some rest 😊"
        : "You're doing great today 👏"
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - Access Control 🛡
    //////////////////////////////////////////////////////////
    
    var isRegisteredPatient: Bool {
        patients.contains { $0.patientCode == userID }
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - CODE ONLY LOGIN 🔐
    //////////////////////////////////////////////////////////
    
    func loginWithCode(userID: String) async -> Bool {
        
        let cleanID = userID.trimmingCharacters(in: .whitespacesAndNewlines)
        
        self.isLoggedIn = false
        self.userName = ""
        self.userID = ""
        
        if cleanID.hasPrefix("DOC") {
            do {
                let response = try await SupabaseManager.shared.client
                    .from("doctors")
                    .select()
                    .eq("doctor_id", value: cleanID)
                    .single()
                    .execute()
                
                let doctor = try JSONDecoder().decode(
                    SupabaseDoctor.self,
                    from: response.data
                )
                
                self.userRole = .doctor
                self.userID = cleanID
                self.userName = doctor.name
                self.isLoggedIn = true
                
                await loadPatientsFromSupabase()
                
                print("✅ Doctor login success")
                return true
                
            } catch {
                print("❌ Doctor login failed:", error.localizedDescription)
                return false
            }
        }
        
        if cleanID.hasPrefix("PAT") {
            do {
                let response = try await SupabaseManager.shared.client
                    .from("patients")
                    .select()
                    .eq("patientCode", value: cleanID)
                    .single()
                    .execute()
                
                let patient = try JSONDecoder().decode(
                    SupabasePatient.self,
                    from: response.data
                )
                
                self.userRole = .patient
                self.userID = cleanID
                self.userName = patient.name
                self.isLoggedIn = true
                
                print("✅ Patient login success")
                return true
                
            } catch {
                print("❌ Patient login failed:", error.localizedDescription)
                return false
            }
        }
        
        print("❌ Invalid code format")
        return false
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - PATIENT SIGNUP ✅
    //////////////////////////////////////////////////////////
    
    func patientSignup(patientID: String, password: String) async -> Bool {
        
        let cleanID = patientID.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard cleanID.hasPrefix("PAT") else { return false }
        
        do {
            try await SupabaseManager.shared.client
                .from("patients")
                .update([
                    "password": password
                ])
                .eq("patientCode", value: cleanID)
                .execute()
            
            print("✅ Patient signup completed")
            return true
            
        } catch {
            print("❌ Signup failed:", error.localizedDescription)
            return false
        }
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - LOGOUT 🚪
    //////////////////////////////////////////////////////////
    
    func logout() {
        self.isLoggedIn = false
        self.userName = ""
        self.userID = ""
        self.stepCount = 0
        self.nextCheckupDate = nil
        
        self.appointments.removeAll()
        self.tasks.removeAll()
        self.prescriptions.removeAll()
        self.chatMessages.removeAll()
        
        print("🚪 User logged out")
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - SUPABASE SYNC 🌐
    //////////////////////////////////////////////////////////
    
    func loadPatientsFromSupabase() async {
        do {
            patients = try await SupabaseManager.shared.fetchPatients()
            print("✅ Patients synced")
        } catch {
            print("❌ Patient sync failed:", error.localizedDescription)
        }
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - CHECKUP 📅
    //////////////////////////////////////////////////////////
    
    func setNextCheckup(date: Date) {
        nextCheckupDate = date
        print("✅ Next checkup:", date)
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - APPOINTMENTS 📅
    //////////////////////////////////////////////////////////
    
    func bookAppointment(doctor: Doctor, date: Date, notes: String) {
        
        let newAppointment = Appointment(
            doctorName: doctor.name,
            patientName: userName,
            date: date,
            status: "Upcoming"
        )
        
        appointments.append(newAppointment)
        
        print("✅ Appointment booked with \(doctor.name)")
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - TASK COMPLETION ✅🔥
    //////////////////////////////////////////////////////////
    
    func toggleTaskCompletion(task: HealthTask) {
        
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        guard tasks[index].isCompleted == false else { return }
        
        tasks[index].isCompleted = true
        
        print("✅ Task completed:", tasks[index].title)
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - TASK FEEDBACK ⭐🔥
    //////////////////////////////////////////////////////////
    
    func submitTaskFeedback(task: HealthTask, score: Int) {
        
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        
        tasks[index].feedbackScore = score
        
        print("⭐ Feedback saved:", score)
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - CHAT 💬
    //////////////////////////////////////////////////////////
    
    func sendMessage(_ text: String, from role: UserRole) {
        
        let cleanText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanText.isEmpty else { return }
        
        let message = ChatMessage(
            sender: role,
            text: cleanText,
            timestamp: Date()
        )
        
        chatMessages.append(message)
        
        print("💬 Message sent:", cleanText)
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - TASKS ✅
    //////////////////////////////////////////////////////////
    
    func addTask(title: String, time: Date, durationInDays: Int, for patient: Patient) {
        
        let newTask = HealthTask(
            title: title,
            time: time,
            isCompleted: false,
            isDailyRecurring: true,
            durationInDays: durationInDays,
            feedbackScore: nil,
            assignedPatientCode: patient.patientCode
        )
        
        tasks.append(newTask)
        
        print("✅ Task assigned to \(patient.name)")
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - PRESCRIPTIONS 💊
    //////////////////////////////////////////////////////////
    
    func savePrescription(_ prescription: Prescription) {
        prescriptions.append(prescription)
        print("✅ Prescription saved")
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - STEPS 👣
    //////////////////////////////////////////////////////////
    
    func addSteps() {
        stepCount += Int.random(in: 50...300)
    }
    
    func resetSteps() {
        stepCount = 0
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - PATIENT ID GENERATOR 👤
    //////////////////////////////////////////////////////////
    
    func generateUniquePatientID() -> String {
        
        var newID: String
        
        repeat {
            newID = "PAT\(Int.random(in: 100...999))"
        } while patients.contains(where: { $0.patientCode == newID })
        
        return newID
    }
    
    //////////////////////////////////////////////////////////
    // MARK: - GLOBAL MOCK DATA 🚀
    //////////////////////////////////////////////////////////
    
    func loadGlobalMockData() {
        
        if doctors.isEmpty {
            doctors.append(
                Doctor(
                    name: "Dr. Alice Smith",
                    specialization: "Cardiology",
                    experience: 10,
                    rating: 4.8,
                    hospitalName: "City Hospital"
                )
            )
        }
        
        if patients.isEmpty {
            patients.append(
                Patient(
                    id: UUID(),
                    name: "Diabetic Patient",
                    age: 45,
                    gender: "Male",
                    condition: "Diabetes",
                    notes: "Lifestyle management required",
                    patientCode: "PAT101"
                )
            )
        }
        
        if tasks.isEmpty {
            
            let patientCode = "PAT101"
            let now = Date()
            
            tasks.append(
                HealthTask(
                    title: "Morning Walk 🚶‍♂️",
                    time: now,
                    isCompleted: false,
                    isDailyRecurring: true,
                    durationInDays: 30,
                    feedbackScore: nil,
                    assignedPatientCode: patientCode
                )
            )
            
            tasks.append(
                HealthTask(
                    title: "Eat Organic Food 🥗",
                    time: now.addingTimeInterval(3600),
                    isCompleted: false,
                    isDailyRecurring: true,
                    durationInDays: 30,
                    feedbackScore: nil,
                    assignedPatientCode: patientCode
                )
            )
            
            tasks.append(
                HealthTask(
                    title: "Drink Warm Water 💧",
                    time: now.addingTimeInterval(7200),
                    isCompleted: false,
                    isDailyRecurring: true,
                    durationInDays: 30,
                    feedbackScore: nil,
                    assignedPatientCode: patientCode
                )
            )
            
            tasks.append(
                HealthTask(
                    title: "Check Blood Sugar 🩸",
                    time: now.addingTimeInterval(10800),
                    isCompleted: false,
                    isDailyRecurring: true,
                    durationInDays: 30,
                    feedbackScore: nil,
                    assignedPatientCode: patientCode
                )
            )
            
            tasks.append(
                HealthTask(
                    title: "Proper Sleep 😴",
                    time: now.addingTimeInterval(14400),
                    isCompleted: false,
                    isDailyRecurring: true,
                    durationInDays: 30,
                    feedbackScore: nil,
                    assignedPatientCode: patientCode
                )
            )
        }
        
        if prescriptions.isEmpty {
            prescriptions.append(
                Prescription(
                    doctorID: "DOC101",
                    doctorName: "Dr. Alice Smith",
                    hospitalName: "City Hospital",
                    patientID: "PAT101",
                    patientName: "Diabetic Patient",
                    age: "45",
                    gender: "Male",
                    complaints: "Fatigue",
                    diagnosis: "Type 2 Diabetes",
                    medicines: [
                        Medicine(
                            name: "Metformin",
                            dosage: "1 tablet",
                            time: "Morning & Night",
                            duration: "30 days"
                        )
                    ],
                    date: Date()
                )
            )
        }
        
        if nextCheckupDate == nil {
            nextCheckupDate = Calendar.current.date(
                byAdding: .day,
                value: 7,
                to: Date()
            )
        }
        
        if appointments.isEmpty {
            appointments.append(
                Appointment(
                    doctorName: "Dr. Alice Smith",
                    patientName: "Diabetic Patient",
                    date: Calendar.current.date(
                        byAdding: .day,
                        value: 7,
                        to: Date()
                    ) ?? Date(),
                    status: "Upcoming"
                )
            )
        }
        
        print("🚀 Mock data loaded")
    }
}
