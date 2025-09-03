# Home Assistant Integration Setup

## Method 1: REST Sensors (Easiest - No Token Needed)

Add this to your Home Assistant `configuration.yaml`:

```yaml
rest:
  - scan_interval: 1
    resource: http://YOUR_RESONANCE_SERVER_IP:3000/biometrics
    sensor:
      - name: "Heart Rate"
        value_template: "{{ value_json.heartRate | round(0) }}"
        unit_of_measurement: "BPM"
        icon: "mdi:heart-pulse"
        
      - name: "Heart Rate Variability"
        value_template: "{{ value_json.heartRateVariability | round(1) }}"
        unit_of_measurement: "ms"
        icon: "mdi:heart"
        
      - name: "Respiratory Rate"
        value_template: "{{ value_json.respiratoryRate }}"
        unit_of_measurement: "/min"
        icon: "mdi:lungs"
        
      - name: "Oxygen Saturation"
        value_template: "{{ value_json.oxygenSaturation }}"
        unit_of_measurement: "%"
        icon: "mdi:water-percent"
```

Replace `YOUR_RESONANCE_SERVER_IP` with:
- `localhost` if HA and Resonance are on same machine
- Your Mac's IP address if different machines

Then restart Home Assistant.

## Method 2: Node-RED Push (Uses Token)

1. **Import the flow** `node-red-to-ha-flow.json` into Node-RED

2. **Edit the "Format for HA" function node** and replace:
   - `YOUR_LONG_LIVED_ACCESS_TOKEN` with your actual token
   - `homeassistant.local` with your HA address

3. **Deploy** the flow

## Method 3: WebSocket (Real-time)

Create a Home Assistant automation that connects directly to the Resonance WebSocket:

```yaml
# In automations.yaml
- alias: "Fetch Biometric Data"
  trigger:
    - platform: time_pattern
      seconds: "/1"
  action:
    - service: rest_command.get_biometrics
      
rest_command:
  get_biometrics:
    url: "http://YOUR_RESONANCE_SERVER_IP:3000/biometrics"
    method: GET
```

## Testing

After setup, check in Home Assistant:
1. Go to Developer Tools → States
2. Search for "sensor.heart_rate" or "sensor.biometric"
3. Values should update every second

## Dashboard Card

Add this card to your Lovelace dashboard:

```yaml
type: vertical-stack
cards:
  - type: gauge
    entity: sensor.heart_rate
    min: 40
    max: 180
    severity:
      green: 60
      yellow: 100
      red: 140
    
  - type: entities
    entities:
      - entity: sensor.heart_rate_variability
        name: HRV
      - entity: sensor.respiratory_rate
        name: Breathing Rate
      - entity: sensor.oxygen_saturation
        name: O2 Saturation
```

## Troubleshooting

1. **No data showing**: Check Resonance server is running (`curl http://localhost:3000/biometrics`)
2. **Connection refused**: Check firewall/network settings
3. **Invalid token**: Regenerate token in HA profile settings