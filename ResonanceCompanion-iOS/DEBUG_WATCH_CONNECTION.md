# Debug Watch Connection Issues

## Common Issues & Solutions:

### 1. "Watch Not Connected" but Heart Rate Shows
This means data IS flowing but the UI status is wrong. The Watch uses `transferUserInfo` as fallback which doesn't update reachability status.

### 2. Check These Settings:

#### On iPhone:
1. Open **Watch** app
2. Go to **Privacy & Security** → **Motion & Fitness**
3. Ensure **Fitness Tracking** is ON
4. Ensure **Heart Rate** is ON

#### On Apple Watch:
1. Open **Settings** app
2. Go to **Privacy & Security** → **Motion & Fitness**
3. Turn ON **Fitness Tracking**
4. Turn ON **Heart Rate**

### 3. Force Reconnection:
1. On iPhone: Force quit the Resonance app
2. On Watch: Force quit the Resonance app
3. Start iPhone app first
4. Then start Watch app
5. Start workout on Watch

### 4. Check Pairing:
- Make sure Watch is paired to THIS iPhone
- Check Bluetooth is ON on both devices
- Keep devices close together

### 5. Debug Output:
Look for these messages in Xcode console:
- "WCSession activated on iPhone"
- "Watch reachable: true/false"
- "Received message from Watch"

### 6. Alternative Test:
If Watch connectivity isn't working but you want to test the server:
1. Just use iPhone's HealthKit data (tap "Request HealthKit Access")
2. The iPhone will stream its own health data

## What "Watch Not Connected" Actually Means:
- `WCSession.isReachable` returns false
- This can be intermittent even when data flows
- Data still gets through via `transferUserInfo` queue
- If heart rate updates on iPhone = IT'S WORKING

## Quick Fix Attempt:
1. On Watch: Swipe up → Airplane mode ON → Wait 5 sec → OFF
2. This forces Bluetooth reconnection
3. Restart both apps