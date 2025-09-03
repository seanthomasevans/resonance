import { WebSocketServer as WSServer } from 'ws';
import { BiometricData } from '../types/biometrics';
import { OSCServer } from '../osc/OSCServer';
import { biometricStore } from '../store/BiometricStore';

export class WebSocketServer {
  private wss: WSServer;
  private oscServer: OSCServer;
  private clients: Set<any> = new Set();

  constructor(port: number = 8080, oscServer: OSCServer) {
    this.wss = new WSServer({ port });
    this.oscServer = oscServer;
    this.setupWebSocketServer();
  }

  private setupWebSocketServer(): void {
    this.wss.on('connection', (ws) => {
      console.log('New WebSocket client connected');
      this.clients.add(ws);

      ws.on('message', (message: string) => {
        try {
          const data = JSON.parse(message.toString());
          
          if (data.type === 'biometrics') {
            const biometrics: BiometricData = data.payload;
            console.log('Received biometric data:', biometrics);
            
            // Store in BiometricStore for HTTP access
            biometricStore.updateData(biometrics);
            
            // Forward to OSC
            this.oscServer.sendBiometrics(biometrics);
          }
        } catch (error) {
          console.error('Error processing message:', error);
        }
      });

      ws.on('close', () => {
        console.log('WebSocket client disconnected');
        this.clients.delete(ws);
      });

      ws.on('error', (error) => {
        console.error('WebSocket error:', error);
        this.clients.delete(ws);
      });

      // Send initial connection confirmation
      ws.send(JSON.stringify({
        type: 'connected',
        message: 'Connected to Resonance server'
      }));
    });

    console.log(`WebSocket server listening on port ${this.wss.options.port}`);
  }

  broadcast(data: any): void {
    const message = JSON.stringify(data);
    this.clients.forEach(client => {
      if (client.readyState === 1) { // OPEN
        client.send(message);
      }
    });
  }

  stop(): void {
    this.wss.close();
    console.log('WebSocket server stopped');
  }
}