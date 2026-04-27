import Foundation
import HealthKit

class HealthKitManager {

    static let shared = HealthKitManager()
    private let healthStore = HKHealthStore()

    private init() {}

    // MARK: - HealthKit Types (SAFE ✅)

    private var stepType: HKQuantityType? {
        HKQuantityType.quantityType(forIdentifier: .stepCount)
    }

    // MARK: - Request Permission ✅

    func requestAuthorization(completion: @escaping (Bool) -> Void) {

        guard HKHealthStore.isHealthDataAvailable() else {
            print("❌ HealthKit not available on this device")
            completion(false)
            return
        }

        guard let stepType = stepType else {
            print("❌ Step Count type unavailable")
            completion(false)
            return
        }

        let readTypes: Set<HKObjectType> = [stepType]

        healthStore.requestAuthorization(toShare: [], read: readTypes) { success, error in
            
            if let error = error {
                print("❌ HealthKit Permission Error:", error.localizedDescription)
            }

            DispatchQueue.main.async {
                print(success ? "✅ HealthKit permission granted" : "❌ HealthKit permission denied")
                completion(success)
            }
        }
    }

    // MARK: - Fetch Today Step Count 👣

    func fetchTodaySteps(completion: @escaping (Double) -> Void) {

        guard let stepType = stepType else {
            print("❌ Step Count type unavailable")
            completion(0)
            return
        }

        let startOfDay = Calendar.current.startOfDay(for: Date())

        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )

        let query = HKStatisticsQuery(
            quantityType: stepType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) { _, result, error in

            var steps: Double = 0

            if let quantity = result?.sumQuantity() {
                steps = quantity.doubleValue(for: HKUnit.count())
            }

            if let error = error {
                print("❌ Step Fetch Error:", error.localizedDescription)
            }

            DispatchQueue.main.async {
                completion(steps)
            }
        }

        healthStore.execute(query)
    }

    // MARK: - Fetch Last 7 Days Steps 📊

    func fetchWeeklySteps(completion: @escaping ([Double]) -> Void) {

        guard let stepType = stepType else {
            print("❌ Step Count type unavailable")
            completion([])
            return
        }

        let calendar = Calendar.current
        let endDate = Date()
        let startDate = calendar.date(byAdding: .day, value: -6, to: endDate)!

        let predicate = HKQuery.predicateForSamples(
            withStart: startDate,
            end: endDate,
            options: .strictStartDate
        )

        var dailySteps: [Double] = []

        let interval = DateComponents(day: 1)

        let query = HKStatisticsCollectionQuery(
            quantityType: stepType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum,
            anchorDate: calendar.startOfDay(for: endDate),
            intervalComponents: interval
        )

        query.initialResultsHandler = { _, results, error in

            if let error = error {
                print("❌ Weekly Step Fetch Error:", error.localizedDescription)
            }

            results?.enumerateStatistics(from: startDate, to: endDate) { stats, _ in
                
                let steps = stats.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0
                dailySteps.append(steps)
            }

            DispatchQueue.main.async {
                completion(dailySteps)
            }
        }

        healthStore.execute(query)
    }
}
