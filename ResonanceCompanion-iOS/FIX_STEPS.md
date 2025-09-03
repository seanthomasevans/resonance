# Steps to Fix HealthKit in Xcode

## Current Status
✅ Info.plist created with HealthKit permissions
✅ Entitlements file has HealthKit enabled
❌ HealthKit framework not linked to Watch target

## Fix in Xcode (Open Now):

### Step 1: Select Watch App Target
1. In the project navigator (left sidebar), click on "ResonanceCompanion" (the blue project icon at the top)
2. In the targets list, select **"ResonanceWatch Watch App"** (NOT the container app)

### Step 2: Add HealthKit Framework
1. Go to the **"General"** tab
2. Scroll down to **"Frameworks, Libraries, and Embedded Content"**
3. Click the **"+"** button
4. Type "HealthKit" in the search box
5. Select **"HealthKit.framework"**
6. Click **"Add"**

### Step 3: Verify HealthKit Capability
1. Still with Watch App target selected, go to **"Signing & Capabilities"** tab
2. If HealthKit capability is not there:
   - Click **"+ Capability"** button
   - Search for "HealthKit"
   - Double-click to add it
3. Make sure these are checked:
   - ✅ Background Delivery (if you want background updates)

### Step 4: Clean and Build
1. Menu: Product → Clean Build Folder (Shift+Cmd+K)
2. Menu: Product → Build (Cmd+B)

### Step 5: Select the Right Scheme
Make sure you have the right scheme selected in the toolbar:
- For testing on Watch: Select "ResonanceWatch Watch App"
- For testing on iPhone: Select "ResonanceCompanion"

## If Still Having Issues:

### Check Bundle IDs
The Watch app bundle ID should be: `com.seanevans.ResonanceCompanion.watchkit.app`
The iPhone app bundle ID should be: `com.seanevans.ResonanceCompanion`

### Verify File Locations
All Watch app files should be in:
`/ResonanceCompanion/ResonanceWatch Watch App/`

## Testing
1. Select Watch simulator as target device
2. Run the app (Cmd+R)
3. The Watch app should:
   - Request HealthKit permission on first launch
   - Show heart rate when workout starts
   - Send data to iPhone app