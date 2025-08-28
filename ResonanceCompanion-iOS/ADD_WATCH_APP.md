# Adding Apple Watch App to Your Project

## Steps to add Watch app target in Xcode:

### 1. Add Watch App Target
- In Xcode, with your project open
- Select your project in the navigator (top blue icon)
- Click the "+" button at the bottom of the targets list
- Choose "watchOS" tab
- Select "Watch App" template
- Click "Next"

### 2. Configure Watch App
- **Product Name**: ResonanceWatch
- **Team**: Select your team
- **Bundle Identifier**: com.resonance.ResonanceCompanion.watchkitapp
- **Language**: Swift
- **User Interface**: SwiftUI
- **Include Notification Scene**: Unchecked
- **Include Complication**: Optional (unchecked for now)
- Click "Finish"

### 3. When Asked About Scheme
- Click "Activate" to activate the Watch app scheme

### 4. Add Watch App Files
- Delete the default ContentView.swift in the Watch app folder
- Right-click on the Watch app folder → Add Files
- Navigate to `~/workspace/resonance/ResonanceCompanion-iOS/WatchApp/`
- Select all files:
  - WatchResonanceApp.swift
  - WatchContentView.swift
  - WatchBiometricManager.swift
  - WatchConnectivityManager.swift
- Check "Copy items if needed"
- Make sure the Watch app target is selected
- Click "Add"

### 5. Add iPhone Connectivity
- Select the iPhone app target
- Right-click on the iPhone app folder → Add Files
- Add `PhoneConnectivityManager.swift`
- Make sure the iPhone app target is selected

### 6. Enable HealthKit for Watch App
- Select the Watch app target
- Go to "Signing & Capabilities"
- Click "+ Capability"
- Add "HealthKit"

### 7. Update Watch App Info.plist
- Select the Watch app's Info.plist
- Add these keys:
  - `NSHealthShareUsageDescription`: "Resonance needs access to stream your biometric data"
  - `NSHealthUpdateUsageDescription`: "Resonance needs to update health data"

### 8. Enable Background Modes (Optional but recommended)
- Select Watch app target
- Signing & Capabilities → + Capability
- Add "Background Modes"
- Check "Workout Processing"

## Testing

### To test on iPhone Simulator:
1. Select the iPhone app scheme
2. Choose iPhone simulator
3. Run (⌘R)

### To test on Real Devices:
1. Connect your iPhone via cable
2. Ensure Apple Watch is paired
3. Select the iPhone app scheme → Your iPhone
4. Run the iPhone app first
5. Then select Watch app scheme → Your Apple Watch
6. Run the Watch app

### Important Notes:
- HealthKit requires real devices (won't work in simulator)
- Make sure both devices are on the same Wi-Fi network
- Update the server IP in WebSocketManager.swift if needed

## How It Works:
```
Apple Watch → WatchConnectivity → iPhone → WebSocket → Resonance Server → OSC
```

The Watch app collects biometrics during a workout session and sends them to the iPhone app, which forwards them to your Resonance server.