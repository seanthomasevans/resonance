# How to Create the Xcode Project

## Steps to create the iOS app in Xcode:

1. **Open Xcode**
   - Launch Xcode from your Applications folder or Launchpad

2. **Create New Project**
   - Click "Create New Project" (or File → New → Project)
   - Choose "iOS" tab
   - Select "App" template
   - Click "Next"

3. **Configure Project Settings**
   - **Product Name**: ResonanceCompanion
   - **Team**: Select your Apple Developer team (or personal team)
   - **Organization Identifier**: com.resonance
   - **Bundle Identifier**: Will auto-fill as com.resonance.ResonanceCompanion
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Use Core Data**: Unchecked
   - **Include Tests**: Optional (unchecked for now)
   - Click "Next"

4. **Save Location**
   - Navigate to: `/Users/seanthomasevans/workspace/resonance/`
   - Create folder name: ResonanceCompanion-iOS
   - Click "Create"

5. **Replace Default Files**
   - In Xcode, delete the default ContentView.swift file
   - Right-click on the project folder → Add Files to "ResonanceCompanion"
   - Navigate to `/Users/seanthomasevans/workspace/resonance/ResonanceCompanion/`
   - Select all 4 Swift files:
     - ContentView.swift
     - ResonanceCompanionApp.swift
     - BiometricManager.swift
     - WebSocketManager.swift
   - Check "Copy items if needed"
   - Click "Add"

6. **Enable HealthKit**
   - Select your project in the navigator
   - Select the app target
   - Go to "Signing & Capabilities" tab
   - Click "+ Capability"
   - Search and add "HealthKit"
   - Check both boxes:
     - Clinical Health Records (optional)
     - Background Delivery

7. **Add Info.plist Keys**
   - Select Info.plist
   - Add these keys:
     - `NSHealthShareUsageDescription`: "Resonance needs access to stream your biometric data to creative applications"
     - `NSHealthUpdateUsageDescription`: "Resonance needs to update health data for biometric streaming"

8. **Build and Run**
   - Select your iPhone as the target device (not simulator - HealthKit requires real device)
   - Press ⌘R or click the Run button

The app is now ready to connect to your Resonance server!