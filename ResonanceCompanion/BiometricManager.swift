import Foundation
import HealthKit
import Combine

class BiometricManager: ObservableObject {
    private let healthStore = HKHealthStore()
    private var queries: [HKQuery] = []
    
    @Published var heartRate: Double?
    @Published var heartRateVariability: Double?
    @Published var respiratoryRate: Double?
    @Published var bodyTemperature: Double?
    @Published var oxygenSaturation: Double?
    
    var webSocketManager: WebSocketManager?
    
    func requestHealthKitAuthorization() {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("HealthKit is not available on this device")
            return
        }
        
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .heartRateVariabilitySDNN)!,
            HKObjectType.quantityType(forIdentifier: .respiratoryRate)!,
            HKObjectType.quantityType(forIdentifier: .bodyTemperature)!,
            HKObjectType.quantityType(forIdentifier: .oxygenSaturation)!
        ]
        
        healthStore.requestAuthorization(toShare: nil, read: typesToRead) { success, error in
            DispatchQueue.main.async {
                if success {
                    print("HealthKit authorization granted")
                } else {
                    print("HealthKit authorization failed: \(error?.localizedDescription ?? "Unknown error")")
                }
            }
        }
    }
    
    func startBiometricCollection() {
        stopBiometricCollection() // Clear any existing queries
        
        // Start monitoring each biometric type
        startHeartRateMonitoring()
        startHRVMonitoring()
        // Add other biometric monitoring as needed
    }
    
    func stopBiometricCollection() {
        queries.forEach { healthStore.stop($0) }
        queries.removeAll()
    }
    
    private func startHeartRateMonitoring() {
        guard let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate) else { return }
        
        let query = HKAnchoredObjectQuery(
            type: heartRateType,
            predicate: nil,
            anchor: nil,
            limit: HKObjectQueryNoLimit
        ) { [weak self] _, samples, _, _, _ in
            self?.processHeartRateSamples(samples)
        }
        
        query.updateHandler = { [weak self] _, samples, _, _, _ in
            self?.processHeartRateSamples(samples)
        }
        
        queries.append(query)
        healthStore.execute(query)
    }
    
    private func startHRVMonitoring() {
        guard let hrvType = HKQuantityType.quantityType(forIdentifier: .heartRateVariabilitySDNN) else { return }
        
        let query = HKAnchoredObjectQuery(
            type: hrvType,
            predicate: nil,
            anchor: nil,
            limit: HKObjectQueryNoLimit
        ) { [weak self] _, samples, _, _, _ in
            self?.processHRVSamples(samples)
        }
        
        query.updateHandler = { [weak self] _, samples, _, _, _ in
            self?.processHRVSamples(samples)
        }
        
        queries.append(query)
        healthStore.execute(query)
    }
    
    private func processHeartRateSamples(_ samples: [HKSample]?) {
        guard let samples = samples as? [HKQuantitySample],
              let mostRecent = samples.last else { return }
        
        let value = mostRecent.quantity.doubleValue(for: HKUnit(from: "count/min"))
        
        DispatchQueue.main.async {
            self.heartRate = value
            self.sendBiometrics()
        }
    }
    
    private func processHRVSamples(_ samples: [HKSample]?) {
        guard let samples = samples as? [HKQuantitySample],
              let mostRecent = samples.last else { return }
        
        let value = mostRecent.quantity.doubleValue(for: HKUnit.secondUnit(with: .milli))
        
        DispatchQueue.main.async {
            self.heartRateVariability = value
            self.sendBiometrics()
        }
    }
    
    private func sendBiometrics() {
        let payload = BiometricPayload(
            timestamp: Int(Date().timeIntervalSince1970 * 1000),
            heartRate: heartRate,
            heartRateVariability: heartRateVariability,
            respiratoryRate: respiratoryRate,
            oxygenSaturation: oxygenSaturation,
            bodyTemperature: bodyTemperature,
            accelerometer: nil,
            gyroscope: nil
        )
        
        webSocketManager?.sendBiometricData(payload)
    }
}