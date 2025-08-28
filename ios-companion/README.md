# Resonance iOS Companion App

This directory contains the Swift code structure for the iOS/watchOS companion app that streams biometric data to the Resonance server.

## Requirements

- Xcode 14+
- iOS 16+ / watchOS 9+
- Apple Developer Account (for HealthKit access)

## Setup Instructions

1. Create a new iOS app project in Xcode
2. Enable HealthKit capability in project settings
3. Add `BiometricStreamer.swift` to your project
4. Update `serverURL` in BiometricStreamer with your server's IP address
5. Add required HealthKit usage descriptions to Info.plist:
   - `NSHealthShareUsageDescription`
   - `NSHealthUpdateUsageDescription`

## Info.plist Requirements

```xml
<key>NSHealthShareUsageDescription</key>
<string>Resonance needs access to your health data to stream biometrics for creative applications</string>
<key>NSHealthUpdateUsageDescription</key>
<string>Resonance needs to update health data for biometric streaming</string>
```

## Usage

```swift
// In your main ViewController or SwiftUI View
let streamer = BiometricStreamer()
streamer.requestHealthKitAuthorization()
```

## WatchOS Companion

For Apple Watch, create a WatchKit extension and use the same BiometricStreamer class with WatchConnectivity framework to relay data through the paired iPhone.