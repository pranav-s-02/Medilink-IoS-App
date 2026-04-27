import Foundation
import Supabase

final class SupabaseManager {
    
    static let shared = SupabaseManager()
    
    let client: SupabaseClient = {
        let url = URL(string: "https://uumdgltwugqrmvbopxdf.supabase.co")!
        let key = "sb_publishable_uJe7_j-H04s4yW3DExaKKA_9Y-7-xKp"
        return SupabaseClient(
            supabaseURL: url,
            supabaseKey: key
        )
    }()
}

//////////////////////////////////////////////////////////////
// MARK: - PATIENTS API
//////////////////////////////////////////////////////////////

extension SupabaseManager {
    
    /// ✅ Fetch Patients
    func fetchPatients() async throws -> [Patient] {
        
        let response = try await client
            .from("patients")
            .select()
            .execute()
        
        let decoded = try JSONDecoder().decode(
            [SupabasePatient].self,
            from: response.data
        )
        
        return decoded.map { $0.toPatient() }
    }
    
    /// ✅ Insert Patient
    func insertPatient(_ patient: Patient) async throws {
        
        let newPatient = InsertPatient(
            patientCode: patient.patientCode,
            name: patient.name,
            age: patient.age,
            gender: patient.gender,
            condition: patient.condition,
            notes: patient.notes
        )
        
        try await client
            .from("patients")
            .insert(newPatient)
            .execute()
    }
}

//////////////////////////////////////////////////////////////
// MARK: - DOCTORS API
//////////////////////////////////////////////////////////////

extension SupabaseManager {
    
    /// ✅ Fetch Doctors
    func fetchDoctors() async throws -> [Doctor] {
        
        let response = try await client
            .from("doctors")
            .select()
            .execute()
        
        let decoded = try JSONDecoder().decode(
            [SupabaseDoctor].self,
            from: response.data
        )
        
        return decoded.map { $0.toDoctor() }
    }
    
    /// ✅ Insert Doctor
    func insertDoctor(
        name: String,
        specialization: String,
        hospital: String,
        doctorID: String
    ) async throws {
        
        let newDoctor = InsertDoctor(
            doctor_id: doctorID,
            name: name,
            specialty: specialization,
            hospital: hospital
        )
        
        try await client
            .from("doctors")
            .insert(newDoctor)
            .execute()
    }
}

//////////////////////////////////////////////////////////////
// MARK: - INSERT MODELS
//////////////////////////////////////////////////////////////

struct InsertPatient: Encodable {
    let patientCode: String
    let name: String
    let age: Int
    let gender: String
    let condition: String
    let notes: String
}

struct InsertDoctor: Encodable {
    let doctor_id: String
    let name: String
    let specialty: String
    let hospital: String
}

//////////////////////////////////////////////////////////////
// MARK: - SUPABASE → APP MODELS
//////////////////////////////////////////////////////////////

struct SupabasePatient: Codable {
    
    let id: String
    let patientCode: String
    let name: String
    let age: Int
    let gender: String
    let condition: String
    let notes: String
    
    func toPatient() -> Patient {
        Patient(
            id: UUID(uuidString: id) ?? UUID(),
            name: name,
            age: age,
            gender: gender,
            condition: condition,
            notes: notes,
            patientCode: patientCode
        )
    }
}

struct SupabaseDoctor: Codable {
    
    let id: String
    let doctor_id: String
    let name: String
    let specialty: String
    let hospital: String
    
    func toDoctor() -> Doctor {
        Doctor(
            name: name,
            specialization: specialty,
            experience: 0,
            rating: 0.0,
            hospitalName: hospital
        )
    }
}
