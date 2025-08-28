import SwiftUI
import HealthKit

struct WatchContentView: View {
    @StateObject private var biometricManager = WatchBiometricManager()
    @StateObject private var connectivityManager = WatchConnectivityManager()
    @State private var isStreaming = false
    
    var body: some View {
        TabView {
            // Main View
            VStack(spacing: 10) {
                // Connection Status
                HStack {
                    Circle()
                        .fill(connectivityManager.isPhoneReachable ? Color.green : Color.red)
                        .frame(width: 8, height: 8)
                    Text(connectivityManager.isPhoneReachable ? "Phone Connected" : "Phone Disconnected")
                        .font(.caption2)
                }
                
                // Heart Rate Display
                VStack(spacing: 5) {
                    Image(systemName: "heart.fill")
                        .font(.title2)
                        .foregroundColor(.red)
                    
                    Text("\(Int(biometricManager.heartRate ?? 0))")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("BPM")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // Start/Stop Button
                Button(action: {
                    if isStreaming {
                        biometricManager.stopWorkout()
                        isStreaming = false
                    } else {
                        biometricManager.startWorkout()
                        isStreaming = true
                    }
                }) {
                    Image(systemName: isStreaming ? "stop.circle.fill" : "play.circle.fill")
                        .font(.title)
                        .foregroundColor(isStreaming ? .red : .green)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .tag(0)
            
            // Stats View
            VStack(alignment: .leading, spacing: 8) {
                Text("Biometrics")
                    .font(.headline)
                
                BiometricRowWatch(
                    label: "HRV",
                    value: biometricManager.hrv,
                    unit: "ms"
                )
                
                BiometricRowWatch(
                    label: "Calories",
                    value: biometricManager.activeCalories,
                    unit: "kcal"
                )
                
                BiometricRowWatch(
                    label: "Distance",
                    value: biometricManager.distance,
                    unit: "m"
                )
            }
            .tag(1)
        }
        .onAppear {
            biometricManager.requestAuthorization()
            biometricManager.connectivityManager = connectivityManager
            connectivityManager.activate()
        }
    }
}

struct BiometricRowWatch: View {
    let label: String
    let value: Double?
    let unit: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
            Text(value != nil ? String(format: "%.1f", value!) : "--")
                .font(.caption)
                .fontWeight(.semibold)
            Text(unit)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

struct WatchContentView_Previews: PreviewProvider {
    static var previews: some View {
        WatchContentView()
    }
}