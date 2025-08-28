import Foundation
import HealthKit
import WatchConnectivity

class BiometricStreamer: NSObject {
    private let healthStore = HKHealthStore()
    private var webSocket: URLSessionWebSocketTask?
    private var session: URLSession?
    private let serverURL = "ws://YOUR_SERVER_IP:8080"
    
    // Health data types to read
    private let healthTypes: Set<HKSampleType> = [
        HKQuantityType.quantityType(forIdentifier: .heartRate)!,
        HKQuantityType.quantityType(forIdentifier: .heartRateVariabilitySDNN)!,
        HKQuantityType.quantityType(forIdentifier: .respiratoryRate)!,
        HKQuantityType.quantityType(forIdentifier: .oxygenSaturation)!
    ]
    
    func requestHealthKitAuthorization() {
        healthStore.requestAuthorization(toShare: nil, read: healthTypes) { success, error in
            if success {
                print("HealthKit authorization granted")
                self.startStreaming()
            } else {
                print("HealthKit authorization failed: \(error?.localizedDescription ?? "Unknown error")")
            }
        }
    }
    
    func connectWebSocket() {
        session = URLSession(configuration: .default)
        guard let url = URL(string: serverURL) else { return }
        webSocket = session?.webSocketTask(with: url)
        webSocket?.resume()
        
        // Send connection message
        let connectMessage = ["type": "connected", "device": "iOS"]
        sendBiometricData(connectMessage)
        
        // Start receiving messages
        receiveMessage()
    }
    
    func startStreaming() {
        connectWebSocket()
        startHeartRateQuery()
        // Add other biometric queries here
    }
    
    private func startHeartRateQuery() {
        let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
        
        let query = HKAnchoredObjectQuery(
            type: heartRateType,
            predicate: nil,
            anchor: nil,
            limit: HKObjectQueryNoLimit
        ) { query, samples, deletedObjects, anchor, error in
            self.processSamples(samples)
        }
        
        query.updateHandler = { query, samples, deletedObjects, anchor, error in
            self.processSamples(samples)
        }
        
        healthStore.execute(query)
    }
    
    private func processSamples(_ samples: [HKSample]?) {
        guard let samples = samples as? [HKQuantitySample] else { return }
        
        for sample in samples {
            if sample.quantityType == HKQuantityType.quantityType(forIdentifier: .heartRate) {
                let heartRate = sample.quantity.doubleValue(for: HKUnit(from: "count/min"))
                
                let biometricData: [String: Any] = [
                    "type": "biometrics",
                    "payload": [
                        "timestamp": Int(Date().timeIntervalSince1970 * 1000),
                        "heartRate": heartRate
                    ]
                ]
                
                sendBiometricData(biometricData)
            }
        }
    }
    
    private func sendBiometricData(_ data: [String: Any]) {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: data),
              let jsonString = String(data: jsonData, encoding: .utf8) else { return }
        
        let message = URLSessionWebSocketTask.Message.string(jsonString)
        webSocket?.send(message) { error in
            if let error = error {
                print("WebSocket send error: \(error)")
            }
        }
    }
    
    private func receiveMessage() {
        webSocket?.receive { [weak self] result in
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    print("Received: \(text)")
                case .data(let data):
                    print("Received data: \(data)")
                @unknown default:
                    break
                }
                self?.receiveMessage() // Continue receiving
            case .failure(let error):
                print("WebSocket receive error: \(error)")
            }
        }
    }
}