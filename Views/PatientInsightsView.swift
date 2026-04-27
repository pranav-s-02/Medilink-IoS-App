import SwiftUI
import Charts

struct PatientInsightsView: View {
    
    var patient: Patient
    
    // ✅ Mock insight data
    let weeklySteps: [StepData] = [
        StepData(day: "Mon", count: 1200),
        StepData(day: "Tue", count: 2100),
        StepData(day: "Wed", count: 1800),
        StepData(day: "Thu", count: 2400),
        StepData(day: "Fri", count: 1600),
        StepData(day: "Sat", count: 2800),
        StepData(day: "Sun", count: 2200)
    ]
    
    var body: some View {
        
        ScrollView {
            VStack(spacing: 20) {
                
                Text("Patient Insights 📊")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(patient.name)
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("Age: \(patient.age) | \(patient.gender)")
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Divider()
                
                // ✅ Steps Graph
                VStack(alignment: .leading) {
                    
                    Text("Weekly Steps Trend 👣")
                        .font(.headline)
                    
                    Chart(weeklySteps) { data in
                        LineMark(
                            x: .value("Day", data.day),
                            y: .value("Steps", data.count)
                        )
                        
                        PointMark(
                            x: .value("Day", data.day),
                            y: .value("Steps", data.count)
                        )
                    }
                    .frame(height: 220)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(16)
                
                // ✅ Quick Stats
                VStack(alignment: .leading, spacing: 10) {
                    
                    Text("Health Summary 🧠")
                        .font(.headline)
                    
                    Text("• Avg Steps: 2100/day")
                    Text("• Task Adherence: 85%")
                    Text("• Medicine Compliance: Good ✅")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(16)
            }
            .padding()
        }
    }
}

// ✅ Chart Model
struct StepData: Identifiable {
    let id = UUID()
    let day: String
    let count: Int
}
