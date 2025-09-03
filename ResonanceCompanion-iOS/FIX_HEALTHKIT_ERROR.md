# Fix "No such module 'HealthKit'" Error

## The Problem
The Watch app is showing "No such module 'HealthKit'" because HealthKit framework needs to be added to the Watch app target.

## Solution Steps in Xcode:

### 1. Add HealthKit Framework
1. Select the **ResonanceWatch Watch App** target in Xcode
2. Go to the **"General"** tab
3. Scroll down to **"Frameworks, Libraries, and Embedded Content"**
4. Click the **"+"** button
5. Search for **"HealthKit.framework"**
6. Add it to the target

### 2. Enable HealthKit Capability
1. With the **ResonanceWatch Watch App** target still selected
2. Go to the **"Signing & Capabilities"** tab
3. Click the **"+ Capability"** button
4. Search for **"HealthKit"**
5. Add the HealthKit capability
6. Check the boxes for:
   - Clinical Health Records (if needed)
   - Background Delivery

### 3. Verify Info.plist
Make sure the Watch app's Info.plist includes:
```xml
<key>NSHealthShareUsageDescription</key>
<string>This app reads your heart rate and other health metrics to stream to creative applications.</string>
<key>NSHealthUpdateUsageDescription</key>
<string>This app records workout sessions to track your biometric data.</string>
```

### 4. Clean and Rebuild
1. Product → Clean Build Folder (Shift+Cmd+K)
2. Product → Build (Cmd+B)

## Alternative: Command Line Fix

If you prefer, we can try adding it via the project file directly:
```bash
# This would require modifying the .pbxproj file
# But it's safer to do through Xcode UI
```

## Verification
After adding HealthKit:
1. The import statement should no longer show an error
2. Build should succeed for Watch target
3. You should be able to deploy to Watch simulator/device