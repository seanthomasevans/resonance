#!/bin/bash

echo "Starting Resonance Demo System..."
echo "================================="

# Kill any existing processes on our ports
lsof -ti:3000 | xargs kill -9 2>/dev/null
lsof -ti:8080 | xargs kill -9 2>/dev/null
lsof -ti:8000 | xargs kill -9 2>/dev/null
lsof -ti:9000 | xargs kill -9 2>/dev/null

# Start the main server
echo "1. Starting Resonance Server..."
npm start &
SERVER_PID=$!

# Wait for server to start
sleep 3

# Start OSC monitor in new terminal
echo "2. Starting OSC Monitor (port 9000)..."
osascript -e 'tell app "Terminal" to do script "cd ~/workspace/resonance && node osc-monitor.js"'

# Wait a bit
sleep 2

# Start test client in new terminal
echo "3. Starting Test Client (simulated biometrics)..."
osascript -e 'tell app "Terminal" to do script "cd ~/workspace/resonance && node test-client.js"'

echo ""
echo "================================="
echo "System Running!"
echo "================================="
echo "- Resonance Server: http://localhost:3000"
echo "- WebSocket: ws://localhost:8080"
echo "- OSC Output: port 9000"
echo ""
echo "To stop: Press Ctrl+C"
echo ""
echo "To connect iOS app:"
echo "1. Open Xcode project"
echo "2. Update server IP in WebSocketManager.swift"
echo "3. Run on device (HealthKit requires real device)"
echo "================================="

# Keep script running
wait $SERVER_PID