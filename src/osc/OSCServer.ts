import * as osc from 'osc';
import { BiometricData } from '../types/biometrics';

export class OSCServer {
  private udpPort: any;
  private oscPort: number;
  private oscHost: string;

  constructor(oscPort: number = 8000, oscHost: string = '127.0.0.1') {
    this.oscPort = oscPort;
    this.oscHost = oscHost;
  }

  start(): Promise<void> {
    return new Promise((resolve, reject) => {
      try {
        this.udpPort = new osc.UDPPort({
          localAddress: this.oscHost,
          localPort: this.oscPort,
          metadata: true
        });

        this.udpPort.on('ready', () => {
          console.log(`OSC Server listening on ${this.oscHost}:${this.oscPort}`);
          resolve();
        });

        this.udpPort.on('error', (err: Error) => {
          console.error('OSC Server error:', err);
          reject(err);
        });

        this.udpPort.open();
      } catch (error) {
        reject(error);
      }
    });
  }

  sendBiometrics(data: BiometricData, targetHost: string = '127.0.0.1', targetPort: number = 9000): void {
    if (!this.udpPort) {
      console.error('OSC Server not initialized');
      return;
    }

    const messages: any[] = [];

    if (data.heartRate !== undefined) {
      messages.push({
        address: '/resonance/heartrate',
        args: [{ type: 'f', value: data.heartRate }]
      });
    }

    if (data.heartRateVariability !== undefined) {
      messages.push({
        address: '/resonance/hrv',
        args: [{ type: 'f', value: data.heartRateVariability }]
      });
    }

    if (data.respiratoryRate !== undefined) {
      messages.push({
        address: '/resonance/respiratory',
        args: [{ type: 'f', value: data.respiratoryRate }]
      });
    }

    if (data.oxygenSaturation !== undefined) {
      messages.push({
        address: '/resonance/oxygen',
        args: [{ type: 'f', value: data.oxygenSaturation }]
      });
    }

    if (data.accelerometer) {
      messages.push({
        address: '/resonance/accelerometer',
        args: [
          { type: 'f', value: data.accelerometer.x },
          { type: 'f', value: data.accelerometer.y },
          { type: 'f', value: data.accelerometer.z }
        ]
      });
    }

    if (data.gyroscope) {
      messages.push({
        address: '/resonance/gyroscope',
        args: [
          { type: 'f', value: data.gyroscope.x },
          { type: 'f', value: data.gyroscope.y },
          { type: 'f', value: data.gyroscope.z }
        ]
      });
    }

    messages.forEach(message => {
      this.udpPort.send(message, targetHost, targetPort);
    });
  }

  stop(): void {
    if (this.udpPort) {
      this.udpPort.close();
      console.log('OSC Server stopped');
    }
  }
}