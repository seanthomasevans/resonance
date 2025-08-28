export interface BiometricData {
  timestamp: number;
  heartRate?: number;
  heartRateVariability?: number;
  respiratoryRate?: number;
  oxygenSaturation?: number;
  bodyTemperature?: number;
  stepCount?: number;
  distance?: number;
  activeCalories?: number;
  restingCalories?: number;
  accelerometer?: {
    x: number;
    y: number;
    z: number;
  };
  gyroscope?: {
    x: number;
    y: number;
    z: number;
  };
}

export interface WatchConnection {
  id: string;
  connected: boolean;
  lastUpdate: number;
}