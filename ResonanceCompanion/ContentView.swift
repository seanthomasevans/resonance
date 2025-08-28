import SwiftUI

struct ContentView: View {
    @StateObject private var biometricManager = BiometricManager()
    @StateObject private var webSocketManager = WebSocketManager()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Connection Status
                HStack {
                    Circle()
                        .fill(webSocketManager.isConnected ? Color.green : Color.red)
                        .frame(width: 12, height: 12)
                    Text(webSocketManager.isConnected ? "Connected" : "Disconnected")
                        .font(.subheadline)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                
                // Server Info
                VStack(alignment: .leading, spacing: 8) {
                    Text("Server: 192.168.1.128:8080")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // Biometric Data Display
                VStack(spacing: 15) {
                    BiometricRow(
                        icon: "heart.fill",
                        title: "Heart Rate",
                        value: biometricManager.heartRate,
                        unit: "BPM",
                        color: .red
                    )
                    
                    BiometricRow(
                        icon: "waveform.path.ecg",
                        title: "HRV",
                        value: biometricManager.heartRateVariability,
                        unit: "ms",
                        color: .purple
                    )
                    
                    BiometricRow(
                        icon: "lungs.fill",
                        title: "Respiratory",
                        value: biometricManager.respiratoryRate,
                        unit: "/min",
                        color: .blue
                    )
                    
                    BiometricRow(
                        icon: "drop.fill",
                        title: "O₂ Saturation",
                        value: biometricManager.oxygenSaturation,
                        unit: "%",
                        color: .cyan
                    )
                    
                    BiometricRow(
                        icon: "thermometer",
                        title: "Temperature",
                        value: biometricManager.bodyTemperature,
                        unit: "°F",
                        color: .orange
                    )
                }
                .padding()
                
                Spacer()
                
                // Control Buttons
                VStack(spacing: 12) {
                    Button(action: {
                        biometricManager.requestHealthKitAuthorization()
                    }) {
                        Label("Request HealthKit Access", systemImage: "heart.text.square")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    
                    Button(action: {
                        if webSocketManager.isConnected {
                            webSocketManager.disconnect()
                            biometricManager.stopBiometricCollection()
                        } else {
                            webSocketManager.connect()
                            biometricManager.webSocketManager = webSocketManager
                            biometricManager.startBiometricCollection()
                        }
                    }) {
                        Label(
                            webSocketManager.isConnected ? "Disconnect" : "Connect & Start Streaming",
                            systemImage: webSocketManager.isConnected ? "stop.circle" : "play.circle"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            }
            .navigationTitle("Resonance")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct BiometricRow: View {
    let icon: String
    let title: String
    let value: Double?
    let unit: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 30)
            
            VStack(alignment: .leading) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value != nil ? String(format: "%.1f", value!) : "--")
                    .font(.title2)
                    .fontWeight(.semibold)
                    + Text(" \(unit)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.horizontal)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}