import { BiometricData } from '../types/biometrics';

export class BiometricStore {
  private latestData: BiometricData = {};
  private history: BiometricData[] = [];
  private maxHistorySize: number = 100;

  updateData(data: BiometricData): void {
    this.latestData = { ...this.latestData, ...data, timestamp: Date.now() };
    
    this.history.push(this.latestData);
    if (this.history.length > this.maxHistorySize) {
      this.history.shift();
    }
  }

  getLatest(): BiometricData {
    return this.latestData;
  }

  getHistory(): BiometricData[] {
    return this.history;
  }

  getLatestValue(key: keyof BiometricData): any {
    return this.latestData[key];
  }

  clear(): void {
    this.latestData = {};
    this.history = [];
  }
}

export const biometricStore = new BiometricStore();