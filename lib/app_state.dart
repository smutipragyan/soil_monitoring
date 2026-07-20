import 'package:flutter/material.dart';

import 'models.dart';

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
  SensorData(
    id: 'ph',
    label: 'pH',
    unit: '',
    icon: Icons.science,
    value: 6.8,
    status: SensorStatus.normal,
  ),
  SensorData(
    id: 'tds',
    label: 'TDS',
    unit: 'ppm',
    icon: Icons.opacity,
    value: 640,
    status: SensorStatus.normal,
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
    address: '192.168.31.50',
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

class AppState {
  List<SensorData> sensors = [];
  List<double> moistureHistory = [];
  List<double> tempHistory = [];
  List<double> humidityHistory = [];
  List<double> lightHistory = [];
  List<double> phHistory = [];
  List<double> tdsHistory = [];
  List<Crop> crops = [];
  List<DeviceInfo> devices = [];
  List<AlertRule> alerts = [];

  bool irrigationActive = false;
  String activeNetwork = 'Wi-Fi';
  String pollingInterval = '10 seconds';
  String retention = '30 days';
  String? selectedBluetoothDevice;
  String? selectedBluetoothAddress;
  String bluetoothStatus = 'Not connected';
  String? lastBluetoothMessage;
  String selectedWifiAddress = '192.168.31.50';
  String wifiStatus = 'Ready';
  Map<String, DateTime?> sensorUpdatedAt = {};

  AppState() {
    reset();
  }

  void _seedHistories() {
    moistureHistory = List.generate(
      12,
      (index) => (sensors[0].value - 8) + index * 0.8,
    );
    tempHistory = List.generate(
      12,
      (index) => (sensors[1].value - 1) + index * 0.15,
    );
    humidityHistory = List.generate(
      12,
      (index) => (sensors[2].value - 4) + index * 0.3,
    );
    lightHistory = List.generate(
      12,
      (index) => (sensors[3].value - 450) + index * 40,
    );
    phHistory = List.generate(
      12,
      (index) => (sensors[4].value - 0.3) + index * 0.05,
    );
    tdsHistory = List.generate(
      12,
      (index) => (sensors[5].value - 60) + index * 5,
    );
  }

  void toggleIrrigation() {
    irrigationActive = !irrigationActive;
    if (irrigationActive) {
      sensors[0].value = (sensors[0].value + 5).clamp(0, 100);
      moistureHistory.add(sensors[0].value);
    }
  }

  void toggleNetwork(String selected) {
    activeNetwork = selected;
  }

  void addCrop(Crop crop) {
    crops.insert(0, crop);
  }

  void updateCrop(Crop updated) {
    final index = crops.indexWhere((crop) => crop.id == updated.id);
    if (index != -1) crops[index] = updated;
  }

  void deleteCrop(String id) {
    crops.removeWhere((crop) => crop.id == id);
  }

  void addDevice(DeviceInfo device) {
    devices.insert(0, device);
  }

  void updateDevice(DeviceInfo updated) {
    final index = devices.indexWhere((device) => device.id == updated.id);
    if (index != -1) devices[index] = updated;
  }

  void deleteDevice(String id) {
    devices.removeWhere((device) => device.id == id);
  }

  void setPollingInterval(String interval) {
    pollingInterval = interval;
  }

  void setRetention(String value) {
    retention = value;
  }

  void reset() {
    sensors = defaultSensors.map(_copySensor).toList();
    crops = defaultCrops.map(_copyCrop).toList();
    devices = defaultDevices.map(_copyDevice).toList();
    alerts = defaultAlerts.map(_copyAlert).toList();
    irrigationActive = false;
    activeNetwork = 'Wi-Fi';
    pollingInterval = '10 seconds';
    retention = '30 days';
    selectedBluetoothDevice = null;
    selectedBluetoothAddress = null;
    bluetoothStatus = 'Not connected';
    lastBluetoothMessage = null;
    selectedWifiAddress = '192.168.31.50';
    wifiStatus = 'Ready';
    _seedHistories();
    final seededAt = DateTime.now().subtract(const Duration(minutes: 1));
    sensorUpdatedAt = {for (final sensor in sensors) sensor.id: seededAt};
    markAllSensorsUnavailable();
  }

  void setBluetoothStatus(String value) {
    bluetoothStatus = value;
  }

  void setBluetoothMessage(String value) {
    lastBluetoothMessage = value;
  }

  void setWifiAddress(String value) {
    selectedWifiAddress = value;
    final index = devices.indexWhere((device) => device.connection == 'Wi-Fi');
    if (index != -1) devices[index].address = value;
  }

  void setWifiStatus(String value) {
    wifiStatus = value;
  }

  SensorData sensorById(String id) {
    return sensors.firstWhere((sensor) => sensor.id == id);
  }

  void updateSensorReading(String id, double value) {
    final sensor = sensorById(id);
    sensor.value = _normalizedSensorValue(id, value);
    sensor.status = _statusFromValue(sensor);
    _historyFor(id)?.add(sensor.value);
    sensorUpdatedAt[id] = DateTime.now();
    _trimHistories();
  }

  void markAllSensorsUnavailable() {
    for (final sensor in sensors) {
      sensor.value = double.nan;
    }
  }

  double _normalizedSensorValue(String id, double value) {
    if (id == 'moisture' && value > 100 && value <= 4095) {
      return (100 - ((value / 4095) * 100)).clamp(0, 100);
    }
    if (id == 'moisture' || id == 'humidity') return value.clamp(0, 100);
    if (id == 'ph') return value.clamp(0, 14);
    return value;
  }

  List<double>? _historyFor(String id) {
    switch (id) {
      case 'moisture':
        return moistureHistory;
      case 'temp':
        return tempHistory;
      case 'humidity':
        return humidityHistory;
      case 'light':
        return lightHistory;
      case 'ph':
        return phHistory;
      case 'tds':
        return tdsHistory;
    }
    return null;
  }

  void _trimHistories() {
    for (final history in [
      moistureHistory,
      tempHistory,
      humidityHistory,
      lightHistory,
      phHistory,
      tdsHistory,
    ]) {
      if (history.length > 50) history.removeAt(0);
    }
  }

  SensorStatus _statusFromValue(SensorData sensor) {
    if (sensor.id == 'moisture') {
      if (sensor.value < 40) return SensorStatus.low;
      if (sensor.value < 50) return SensorStatus.fair;
      return SensorStatus.optimal;
    }
    if (sensor.id == 'temp') {
      if (sensor.value > 35) return SensorStatus.high;
      if (sensor.value < 10) return SensorStatus.low;
      return SensorStatus.normal;
    }
    if (sensor.id == 'humidity') {
      return sensor.value > 85 ? SensorStatus.high : SensorStatus.normal;
    }
    if (sensor.id == 'light') {
      return sensor.value < 500 ? SensorStatus.low : SensorStatus.optimal;
    }
    if (sensor.id == 'ph') {
      if (sensor.value < 5.8) return SensorStatus.low;
      if (sensor.value > 7.5) return SensorStatus.high;
      return SensorStatus.normal;
    }
    if (sensor.id == 'tds') {
      if (sensor.value < 300) return SensorStatus.low;
      if (sensor.value > 1200) return SensorStatus.high;
      return SensorStatus.normal;
    }
    return SensorStatus.normal;
  }
}

SensorData _copySensor(SensorData s) => SensorData(
  id: s.id,
  label: s.label,
  unit: s.unit,
  icon: s.icon,
  value: s.value,
  status: s.status,
);

Crop _copyCrop(Crop c) => Crop(
  id: c.id,
  name: c.name,
  field: c.field,
  area: c.area,
  stage: c.stage,
  day: c.day,
  device: c.device,
  water: c.water,
  pesticide: c.pesticide,
  moisture: c.moisture,
  nutrients: c.nutrients,
  status: c.status,
  plantingDate: c.plantingDate,
);

DeviceInfo _copyDevice(DeviceInfo d) => DeviceInfo(
  id: d.id,
  name: d.name,
  mac: d.mac,
  sensors: List<String>.from(d.sensors),
  connection: d.connection,
  address: d.address,
  signal: d.signal,
  online: d.online,
);

AlertRule _copyAlert(AlertRule a) =>
    AlertRule(id: a.id, severity: a.severity, message: a.message);
