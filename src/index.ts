import express from 'express';
import { OSCServer } from './osc/OSCServer';
import { WebSocketServer } from './server/WebSocketServer';
import { biometricStore } from './store/BiometricStore';
import * as dotenv from 'dotenv';

dotenv.config();

const app = express();
const HTTP_PORT = process.env.HTTP_PORT ? parseInt(process.env.HTTP_PORT) : 3000;
const WS_PORT = process.env.WS_PORT ? parseInt(process.env.WS_PORT) : 8080;
const OSC_PORT = process.env.OSC_PORT ? parseInt(process.env.OSC_PORT) : 8000;
const OSC_TARGET_PORT = process.env.OSC_TARGET_PORT ? parseInt(process.env.OSC_TARGET_PORT) : 9000;

app.use(express.json());

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ 
    status: 'healthy',
    services: {
      http: `Running on port ${HTTP_PORT}`,
      websocket: `Running on port ${WS_PORT}`,
      osc: `Running on port ${OSC_PORT}, sending to port ${OSC_TARGET_PORT}`
    }
  });
});

// Get all latest biometric data
app.get('/biometrics', (req, res) => {
  res.json(biometricStore.getLatest());
});

// Get specific biometric value
app.get('/biometrics/:metric', (req, res) => {
  const metric = req.params.metric;
  const value = biometricStore.getLatestValue(metric as any);
  
  if (value === undefined) {
    res.status(404).json({ error: `Metric ${metric} not found` });
  } else {
    res.json({ [metric]: value });
  }
});

// Get biometric history
app.get('/biometrics-history', (req, res) => {
  res.json(biometricStore.getHistory());
});

async function start() {
  try {
    // Initialize OSC Server
    const oscServer = new OSCServer(OSC_PORT);
    await oscServer.start();

    // Initialize WebSocket Server
    const wsServer = new WebSocketServer(WS_PORT, oscServer);

    // Start HTTP server
    app.listen(HTTP_PORT, () => {
      console.log(`
========================================
         RESONANCE SERVER STARTED
========================================
HTTP API:    http://localhost:${HTTP_PORT}
WebSocket:   ws://localhost:${WS_PORT}
OSC Server:  Port ${OSC_PORT}
OSC Target:  Port ${OSC_TARGET_PORT}
========================================
      `);
    });

    // Graceful shutdown
    process.on('SIGINT', () => {
      console.log('\nShutting down Resonance server...');
      oscServer.stop();
      wsServer.stop();
      process.exit(0);
    });

  } catch (error) {
    console.error('Failed to start server:', error);
    process.exit(1);
  }
}

start();