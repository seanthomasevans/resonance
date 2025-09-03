# Test Sequence to Avoid Crashes

## Build Order (IMPORTANT):

### Step 1: iPhone App ONLY
1. Select "ResonanceCompanion" scheme (NOT ResonanceWatch)
2. Select iPhone simulator or device
3. Clean: Shift+Cmd+K
4. Build and Run: Cmd+R
5. Wait for app to fully launch
6. Tap "Connect & Start Streaming" button
7. Verify server connection (green dot at top)

### Step 2: Watch App (After iPhone is running)
1. DO NOT stop the iPhone app
2. Switch scheme to "ResonanceWatch Watch App"
3. Select Watch simulator or device
4. Build and Run: Cmd+R
5. The Watch app should launch without crashing iPhone app

## If Still Crashing:

### Option A: Simulator Testing
1. Use iPhone Simulator + Watch Simulator
2. This avoids real device pairing issues

### Option B: Delete and Reinstall
1. Delete both apps from devices
2. In Xcode: Product → Clean Build Folder
3. Delete DerivedData:
   ```
   rm -rf ~/Library/Developer/Xcode/DerivedData/ResonanceCompanion-*
   ```
4. Restart Xcode
5. Follow build order above

### Option C: Disable Watch Connectivity Temporarily
1. Comment out WCSession activation in PhoneConnectivityManager
2. Build and run iPhone app
3. Uncomment and rebuild
4. This isolates if WCSession is the issue

## Debug Console Messages to Look For:

### Good:
- "PhoneConnectivityManager: Activating WCSession"
- "WCSession activated on iPhone with state: 2"
- "Watch: Activating WCSession"

### Bad:
- "WCSession already has a delegate" (means double initialization)
- Any crash with "WCSession" in the stack trace

## Common Crash Causes:
1. Both apps trying to be WCSession delegate simultaneously
2. WCSession activated multiple times
3. UI updates from background thread
4. Force unwrapping nil values

## Testing Without Watch:
If Watch connectivity keeps crashing:
1. Just use iPhone app alone
2. It can still stream iPhone's HealthKit data
3. Server will receive data from iPhone sensors