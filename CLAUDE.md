# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Resonance is a Node.js/TypeScript application that bridges Apple Watch biometric data to OSC (Open Sound Control) for use in real-time applications like Unreal Engine, TouchDesigner, and other creative tools.

## Key Commands

### Development
```bash
npm run dev       # Start development server with hot reload (tsx watch)
npm run build     # Compile TypeScript to JavaScript
npm start         # Run production server
```

### Code Quality
```bash
npm run lint      # Run ESLint on TypeScript files
npm run format    # Format code with Prettier
npm test          # Run Jest tests
```

## Architecture

### Core Components

1. **OSC Server** (`src/osc/OSCServer.ts`)
   - Manages UDP port for OSC communication
   - Sends biometric data to configurable target (default: localhost:9000)
   - Message namespace: `/resonance/*`

2. **WebSocket Server** (`src/server/WebSocketServer.ts`)
   - Receives biometric data from Apple Watch companion app
   - Forwards data to OSC server
   - Manages client connections

3. **Main Server** (`src/index.ts`)
   - Orchestrates all services
   - Express HTTP server for health checks
   - Graceful shutdown handling

### Data Flow
```
Apple Watch → iOS App → WebSocket (port 8080) → Resonance Server → OSC (port 9000) → Target Application
```

### Type System
- `BiometricData` interface in `src/types/biometrics.ts` defines all supported biometric fields
- All biometric values are optional to handle partial data updates

## OSC Protocol

All messages use `/resonance/` prefix:
- Single values: `/resonance/heartrate` (float)
- Multi-dimensional: `/resonance/accelerometer` (3 floats: x, y, z)

## Environment Configuration

Uses `.env` file (see `.env.example`):
- `HTTP_PORT`: REST API port (default: 3000)
- `WS_PORT`: WebSocket server port (default: 8080)  
- `OSC_PORT`: OSC server bind port (default: 8000)
- `OSC_TARGET_PORT`: OSC destination port (default: 9000)

## Testing Approach

- Unit tests with Jest
- Test files in `tests/` directory
- Mock OSC and WebSocket connections for isolated testing

## Future Development Areas

1. **iOS Companion App**: Needs to be built using Swift/HealthKit
2. **Authentication**: Add token-based auth for WebSocket connections
3. **Data Persistence**: Optional recording/playback of biometric streams
4. **Multiple Targets**: Support broadcasting to multiple OSC endpoints
5. **Data Filtering**: Smoothing algorithms for noisy sensor data