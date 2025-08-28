import Foundation

struct BiometricPayload: Codable {
    let timestamp: Int
    let heartRate: Double?
    let heartRateVariability: Double?
    let respiratoryRate: Double?
    let oxygenSaturation: Double?
    let bodyTemperature: Double?
    let accelerometer: AccelerometerData?
    let gyroscope: GyroscopeData?
}

struct AccelerometerData: Codable {
    let x: Double
    let y: Double
    let z: Double
}

struct GyroscopeData: Codable {
    let x: Double
    let y: Double
    let z: Double
}

struct BiometricMessage: Codable {
    let type: String = "biometrics"
    let payload: BiometricPayload
}

class WebSocketManager: NSObject, ObservableObject {
    private var webSocketTask: URLSessionWebSocketTask?
    private var urlSession: URLSession?
    
    // Update this to your computer's IP address when testing on real device
    private let serverURL = URL(string: "ws://192.168.1.128:8080")!
    
    @Published var isConnected = false
    
    override init() {
        super.init()
        let config = URLSessionConfiguration.default
        urlSession = URLSession(configuration: config, delegate: self, delegateQueue: nil)
    }
    
    func connect() {
        guard webSocketTask == nil else { return }
        
        webSocketTask = urlSession?.webSocketTask(with: serverURL)
        webSocketTask?.resume()
        
        print("Connecting to: \(serverURL)")
        startListening()
    }
    
    func disconnect() {
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        updateConnectionStatus(false)
    }
    
    func sendBiometricData(_ payload: BiometricPayload) {
        guard isConnected else { return }
        
        do {
            let message = BiometricMessage(payload: payload)
            let jsonData = try JSONEncoder().encode(message)
            
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                let message = URLSessionWebSocketTask.Message.string(jsonString)
                webSocketTask?.send(message) { error in
                    if let error = error {
                        print("Send error: \(error)")
                    }
                }
            }
        } catch {
            print("Encoding error: \(error)")
        }
    }
    
    private func startListening() {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    print("Received: \(text)")
                    if text.contains("connected") {
                        self?.updateConnectionStatus(true)
                    }
                case .data(let data):
                    print("Received data: \(data.count) bytes")
                @unknown default:
                    break
                }
                self?.startListening()
                
            case .failure(let error):
                print("Receive error: \(error)")
                self?.handleConnectionError()
            }
        }
    }
    
    private func handleConnectionError() {
        updateConnectionStatus(false)
        webSocketTask = nil
        
        // Auto-reconnect after 5 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            print("Attempting to reconnect...")
            self.connect()
        }
    }
    
    private func updateConnectionStatus(_ connected: Bool) {
        DispatchQueue.main.async {
            self.isConnected = connected
            print(connected ? "Connected" : "Disconnected")
        }
    }
}

extension WebSocketManager: URLSessionWebSocketDelegate {
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
        updateConnectionStatus(true)
    }
    
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) {
        updateConnectionStatus(false)
    }
}