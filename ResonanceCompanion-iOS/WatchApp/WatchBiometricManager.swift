import Foundation
import HealthKit
import WatchKit

class WatchBiometricManager: NSObject, ObservableObject {
    private let healthStore = HKHealthStore()
    private var workoutSession: HKWorkoutSession?
    private var workoutBuilder: HKLiveWorkoutBuilder?
    
    @Published var heartRate: Double?
    @Published var hrv: Double?
    @Published var activeCalories: Double?
    @Published var distance: Double?
    
    var connectivityManager: WatchConnectivityManager?
    
    override init() {
        super.init()
    }
    
    func requestAuthorization() {
        let typesToShare: Set = [
            HKQuantityType.workoutType()
        ]
        
        let typesToRead: Set = [
            HKQuantityType.quantityType(forIdentifier: .heartRate)!,
            HKQuantityType.quantityType(forIdentifier: .heartRateVariabilitySDNN)!,
            HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning)!,
            HKObjectType.activitySummaryType()
        ]
        
        healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead) { success, error in
            if success {
                print("HealthKit authorization granted on Watch")
            } else {
                print("HealthKit authorization failed: \(error?.localizedDescription ?? "Unknown")")
            }
        }
    }
    
    func startWorkout() {
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .other
        configuration.locationType = .indoor
        
        do {
            workoutSession = try HKWorkoutSession(
                healthStore: healthStore,
                configuration: configuration
            )
            workoutBuilder = workoutSession?.associatedWorkoutBuilder()
            
            workoutBuilder?.dataSource = HKLiveWorkoutDataSource(
                healthStore: healthStore,
                workoutConfiguration: configuration
            )
            
            workoutSession?.delegate = self
            workoutBuilder?.delegate = self
            
            let startDate = Date()
            workoutSession?.startActivity(with: startDate)
            workoutBuilder?.beginCollection(withStart: startDate) { success, error in
                if success {
                    print("Workout collection started")
                } else {
                    print("Failed to start collection: \(error?.localizedDescription ?? "Unknown")")
                }
            }
        } catch {
            print("Failed to start workout: \(error)")
        }
    }
    
    func stopWorkout() {
        workoutSession?.end()
        workoutBuilder?.endCollection(withEnd: Date()) { success, error in
            if success {
                self.workoutBuilder?.finishWorkout { workout, error in
                    print("Workout finished")
                }
            }
        }
    }
    
    private func sendBiometricData() {
        let data: [String: Any] = [
            "type": "biometrics",
            "payload": [
                "timestamp": Int(Date().timeIntervalSince1970 * 1000),
                "heartRate": heartRate as Any,
                "heartRateVariability": hrv as Any,
                "activeCalories": activeCalories as Any,
                "distance": distance as Any,
                "source": "watch"
            ]
        ]
        
        connectivityManager?.sendMessage(data)
    }
}

// MARK: - HKWorkoutSessionDelegate
extension WatchBiometricManager: HKWorkoutSessionDelegate {
    func workoutSession(_ workoutSession: HKWorkoutSession,
                       didChangeTo toState: HKWorkoutSessionState,
                       from fromState: HKWorkoutSessionState,
                       date: Date) {
        print("Workout state changed: \(fromState.rawValue) -> \(toState.rawValue)")
    }
    
    func workoutSession(_ workoutSession: HKWorkoutSession,
                       didFailWithError error: Error) {
        print("Workout session failed: \(error)")
    }
}

// MARK: - HKLiveWorkoutBuilderDelegate
extension WatchBiometricManager: HKLiveWorkoutBuilderDelegate {
    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {
        // Handle workout events
    }
    
    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder,
                       didCollectDataOf collectedTypes: Set<HKSampleType>) {
        for type in collectedTypes {
            guard let quantityType = type as? HKQuantityType else { continue }
            
            switch quantityType {
            case HKQuantityType.quantityType(forIdentifier: .heartRate):
                if let statistics = workoutBuilder.statistics(for: quantityType) {
                    let heartRateUnit = HKUnit.count().unitDivided(by: HKUnit.minute())
                    let value = statistics.mostRecentQuantity()?.doubleValue(for: heartRateUnit)
                    
                    DispatchQueue.main.async {
                        self.heartRate = value
                        self.sendBiometricData()
                    }
                }
                
            case HKQuantityType.quantityType(forIdentifier: .heartRateVariabilitySDNN):
                if let statistics = workoutBuilder.statistics(for: quantityType) {
                    let value = statistics.mostRecentQuantity()?.doubleValue(for: HKUnit.secondUnit(with: .milli))
                    
                    DispatchQueue.main.async {
                        self.hrv = value
                    }
                }
                
            case HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned):
                if let statistics = workoutBuilder.statistics(for: quantityType) {
                    let value = statistics.sumQuantity()?.doubleValue(for: HKUnit.kilocalorie())
                    
                    DispatchQueue.main.async {
                        self.activeCalories = value
                    }
                }
                
            case HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning):
                if let statistics = workoutBuilder.statistics(for: quantityType) {
                    let value = statistics.sumQuantity()?.doubleValue(for: HKUnit.meter())
                    
                    DispatchQueue.main.async {
                        self.distance = value
                    }
                }
                
            default:
                break
            }
        }
    }
}