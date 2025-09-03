# OSC Connection Guide for External Applications

## Overview
Resonance streams real-time biometric data from Apple Watch to any OSC-compatible application. This guide explains how to connect your application to receive this data.

## Connection Details

### OSC Server Configuration
- **Protocol**: UDP
- **Receiving Port**: 9000 (default)
- **Host**: Same machine running the Resonance server (e.g., 192.168.1.128)
- **Message Format**: OSC bundles with `/resonance/` namespace

## Available OSC Messages

All messages are sent as floating-point values:

| OSC Address | Data Type | Description | Range |
|------------|-----------|-------------|-------|
| `/resonance/heartrate` | float | Heart rate in BPM | 0-220 |
| `/resonance/hrv` | float | Heart rate variability in ms | 0-200 |
| `/resonance/respiratory` | float | Respiratory rate per minute | 0-50 |
| `/resonance/oxygen` | float | Oxygen saturation percentage | 0-100 |
| `/resonance/temperature` | float | Body temperature in Fahrenheit | 90-110 |
| `/resonance/accelerometer` | 3 floats (x,y,z) | Accelerometer data | -2 to 2 |
| `/resonance/gyroscope` | 3 floats (x,y,z) | Gyroscope data | varies |

## Connecting Your Application

### TouchDesigner
1. Add an **OSC In DAT** node
2. Configure:
   - Network Port: `9000`
   - Active: `On`
3. Parse incoming messages using the address patterns above

### Unreal Engine (OSCpack Plugin)
1. Install OSCpack plugin
2. Create OSC Server:
   - Port: `9000`
   - Auto-start: `true`
3. Subscribe to addresses:
   ```cpp
   OSCServer->RegisterMessageHandler("/resonance/heartrate", OnHeartRateReceived);
   OSCServer->RegisterMessageHandler("/resonance/hrv", OnHRVReceived);
   ```

### Max/MSP
1. Create `udpreceive` object
2. Set port: `udpreceive 9000`
3. Connect to `route` object with patterns:
   ```
   route /resonance/heartrate /resonance/hrv /resonance/respiratory
   ```

### Pure Data
1. Create `[netreceive -u -b]` object
2. Set port: `[netreceive -u -b 9000]`
3. Parse with `[oscparse]` and `[route]`

### Processing (oscP5 Library)
```java
import oscP5.*;

OscP5 oscP5;

void setup() {
  oscP5 = new OscP5(this, 9000);
}

void oscEvent(OscMessage msg) {
  if (msg.checkAddrPattern("/resonance/heartrate")) {
    float heartRate = msg.get(0).floatValue();
    // Use heart rate data
  }
}
```

### Python (python-osc)
```python
from pythonosc import dispatcher
from pythonosc import osc_server

def heartrate_handler(unused_addr, heartrate):
    print(f"Heart Rate: {heartrate} BPM")

dispatcher = dispatcher.Dispatcher()
dispatcher.map("/resonance/heartrate", heartrate_handler)
dispatcher.map("/resonance/hrv", hrv_handler)

server = osc_server.ThreadingOSCUDPServer(("0.0.0.0", 9000), dispatcher)
server.serve_forever()
```

### SuperCollider
```supercollider
OSCdef(\heartrate, { |msg|
    var bpm = msg[1];
    ("Heart Rate: " ++ bpm ++ " BPM").postln;
}, '/resonance/heartrate');
```

## Testing Your Connection

### Using the OSC Monitor Script
The repository includes a test script to verify OSC data reception:

```bash
cd /Users/seanthomasevans/workspace/resonance/
node osc-monitor.js
```

This will display all incoming OSC messages on port 9000.

### Manual Testing with oscsend
Test with command-line tools:
```bash
# Install oscsend (Mac)
brew install liblo

# Send test message
oscsend localhost 9000 /resonance/heartrate f 75.0
```

## Data Flow Architecture

```
Apple Watch (HealthKit)
    ↓ (WatchConnectivity)
iPhone App
    ↓ (WebSocket - port 8080)
Resonance Server (Node.js)
    ↓ (OSC UDP - port 9000)
Your Creative Application
```

## Update Rates
- **Heart Rate**: ~2Hz (every 0.5 seconds when active)
- **HRV**: When available from HealthKit
- **Respiratory**: When available (requires Apple Watch Series 3+)
- **O2 Saturation**: When available (requires Apple Watch Series 6+)
- **Temperature**: When available (requires supported Apple Watch)

## Network Configuration

### Local Network
If running on the same machine:
- Host: `localhost` or `127.0.0.1`
- Port: `9000`

### Remote Network
If running on different machines:
1. Ensure both devices are on the same network
2. Use the server machine's IP address (e.g., `192.168.1.128`)
3. Configure firewall to allow UDP port 9000

### Finding Your Server IP
```bash
# Mac/Linux
ifconfig | grep "inet "

# Windows
ipconfig
```

## Troubleshooting

### Not Receiving Data
1. **Check server is running**: Look for "OSC Server listening on 127.0.0.1:8000" in console
2. **Verify port 9000 is free**: `lsof -i :9000` (Mac/Linux)
3. **Check firewall settings**: Allow UDP traffic on port 9000
4. **Test with monitor script**: `node osc-monitor.js`

### Data Intermittent
1. **Check Watch connection**: Ensure Watch app shows "Streaming"
2. **Verify iPhone app**: Should show real-time values
3. **Check network stability**: Both devices on same WiFi

### Wrong Values
- Heart rate of 0 usually means Watch app needs to be restarted
- Missing biometrics may require HealthKit permissions
- Respiratory/O2/Temperature require newer Apple Watch models

## Example Applications

### Heart Rate Visualizer (TouchDesigner)
1. OSC In DAT → Select → Trail CHOP → Math CHOP (range 50-150)
2. Connect to geometry instancing or particle system
3. Map BPM to color, size, or emission rate

### Breathing Meditation (Unreal Engine)
1. Receive respiratory rate via OSC
2. Map to environment lighting intensity
3. Synchronize ambient audio to breathing rhythm

### Biometric Music (Max/MSP)
1. Route heart rate to tempo control
2. Map HRV to filter resonance
3. Use accelerometer for spatial panning

## Support

For issues or questions:
- GitHub: https://github.com/anthropics/claude-code/issues
- Check server logs for connection details
- Use `osc-monitor.js` for debugging

## License
See main project README for licensing information.