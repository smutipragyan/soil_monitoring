import 'models.dart';
import 'package:flutter/material.dart';

final List<SensorData> defaultSensors = [
  SensorData(
    id: 'moisture',
    label: 'Soil Moisture',
    unit: '%',
    icon: Icons.water_drop,
    value: 82.7,
    status: SensorStatus.optimal,
  ),
  SensorData(
    id: 'temp',
    label: 'Temperature',
    unit: '°C',
    icon: Icons.thermostat,
    value: 33.2,
    status: SensorStatus.normal,
  ),
  SensorData(
    id: 'humidity',
    label: 'Humidity',
    unit: '%',
    icon: Icons.cloud,
    value: 79.6,
    status: SensorStatus.normal,
  ),
  SensorData(
    id: 'light',
    label: 'Light',
    unit: 'lux',
    icon: Icons.wb_sunny,
    value: 5900,
    status: SensorStatus.optimal,
  ),
];

final List<Crop> defaultCrops = [
  Crop(
    id: 'c1',
    name: 'Wheat',
    field: 'Field A',
    area: 2.4,
    stage: 'Tillering',
    day: 42,
    device: 'ESP32-FieldA-01',
    water: 12,
    pesticide: 2.4,
    moisture: 75,
    nutrients: 82,
    status: 'Healthy',
    plantingDate: '2025-01-23',
  ),
  Crop(
    id: 'c2',
    name: 'Rice',
    field: 'Field B',
    area: 1.8,
    stage: 'Vegetative',
    day: 18,
    device: 'ESP32-FieldB-02',
    water: 18,
    pesticide: 1.8,
    moisture: 92,
    nutrients: 55,
    status: 'Needs water',
    plantingDate: '2025-03-17',
  ),
];

final List<DeviceInfo> defaultDevices = [
  DeviceInfo(
    id: 'd1',
    name: 'ESP32-FieldA-01',
    mac: 'A4:CF:12:3E:FF:01',
    sensors: ['Soil', 'Temp', 'Humidity'],
    connection: 'Wi-Fi',
    address: '192.168.1.42',
    signal: -51,
    online: true,
  ),
  DeviceInfo(
    id: 'd2',
    name: 'ESP32-FieldB-02',
    mac: 'A4:CF:12:4F:AB:22',
    sensors: ['Soil', 'Moisture', 'Light'],
    connection: 'Wi-Fi',
    address: '192.168.1.45',
    signal: -74,
    online: true,
  ),
  DeviceInfo(
    id: 'd3',
    name: 'ESP32-Weather-03',
    mac: 'A4:CF:12:5A:CD:33',
    sensors: ['Wind', 'Rain', 'Pressure'],
    connection: 'LoRa',
    address: '0x3E00',
    signal: -60,
    online: false,
  ),
];

final List<AlertRule> defaultAlerts = [
  AlertRule(
    id: 'a1',
    severity: 'Warning',
    message: 'Field B: Soil moisture below 50%',
  ),
  AlertRule(
    id: 'a2',
    severity: 'Info',
    message: 'Field A: Temperature is getting warm',
  ),
];
