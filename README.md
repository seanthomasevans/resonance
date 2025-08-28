# Resonance

Stream Apple Watch biometrics to OSC for real-time applications like Unreal Engine, TouchDesigner, and other creative tools.

## Overview

Resonance bridges the gap between body data and digital experiences by streaming real-time biometric data from Apple Watch to any OSC-compatible application. Perfect for:

- Interactive installations
- VR/AR experiences in Unreal Engine
- Live performances with TouchDesigner
- Health visualization projects
- Biofeedback applications

## Features

- **Real-time streaming** of Apple Watch biometrics via WebSocket
- **OSC output** compatible with Unreal Engine, TouchDesigner, Max/MSP, etc.
- **Multiple biometric channels**: heart rate, HRV, respiratory rate, motion data
- **Low latency** architecture for responsive interactions
- **Flexible routing** with configurable OSC addresses

## Architecture

```
Apple Watch → iOS Companion App → WebSocket → Resonance Server → OSC → Creative Applications
```

## Supported Biometrics

- Heart Rate (`/resonance/heartrate`)
- Heart Rate Variability (`/resonance/hrv`)
- Respiratory Rate (`/resonance/respiratory`)
- Oxygen Saturation (`/resonance/oxygen`)
- Accelerometer (`/resonance/accelerometer`)
- Gyroscope (`/resonance/gyroscope`)

## Quick Start

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/resonance.git
cd resonance

# Install dependencies
npm install

# Copy environment variables
cp .env.example .env

# Build the project
npm run build

# Start the server
npm start
```

### Development Mode

```bash
npm run dev
```

## Configuration

Edit `.env` file to configure ports:

```env
HTTP_PORT=3000      # REST API port
WS_PORT=8080        # WebSocket port for receiving data
OSC_PORT=8000       # OSC server port
OSC_TARGET_PORT=9000 # Port to send OSC messages to
```

## OSC Message Format

All OSC messages use the `/resonance/` namespace:

| Address | Type | Description |
|---------|------|-------------|
| `/resonance/heartrate` | float | BPM (30-220) |
| `/resonance/hrv` | float | Heart rate variability in ms |
| `/resonance/respiratory` | float | Breaths per minute |
| `/resonance/oxygen` | float | SpO2 percentage (0-100) |
| `/resonance/accelerometer` | float, float, float | X, Y, Z acceleration |
| `/resonance/gyroscope` | float, float, float | X, Y, Z rotation |

## Unreal Engine Integration

1. Install the OSC plugin in Unreal Engine
2. Configure OSC listener on port 9000 (or your configured `OSC_TARGET_PORT`)
3. Create OSC event handlers for `/resonance/*` addresses
4. Map biometric data to your desired parameters

## API Endpoints

- `GET /health` - Server health check and service status

## WebSocket Protocol

Connect to `ws://localhost:8080` and send biometric data:

```json
{
  "type": "biometrics",
  "payload": {
    "timestamp": 1234567890,
    "heartRate": 72,
    "heartRateVariability": 45,
    "respiratoryRate": 16
  }
}
```

## Development

```bash
# Run tests
npm test

# Lint code
npm run lint

# Format code
npm run format
```

## License

MIT