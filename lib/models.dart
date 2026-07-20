import 'package:flutter/material.dart';

enum SensorStatus { optimal, normal, fair, high, low }

class SensorData {
  final String id;
  final String label;
  final String unit;
  final IconData icon;
  double value;
  SensorStatus status;

  SensorData({
    required this.id,
    required this.label,
    required this.unit,
    required this.icon,
    required this.value,
    required this.status,
  });

  String get statusLabel {
    switch (status) {
      case SensorStatus.low:
        return 'Low';
      case SensorStatus.fair:
        return 'Fair';
      case SensorStatus.high:
        return 'High';
      case SensorStatus.normal:
        return 'Normal';
      case SensorStatus.optimal:
        return 'Optimal';
    }
  }

  Color get statusColor {
    switch (status) {
      case SensorStatus.low:
        return Colors.orange;
      case SensorStatus.fair:
        return Colors.amber;
      case SensorStatus.high:
        return Colors.red;
      case SensorStatus.normal:
        return Colors.lightGreen;
      case SensorStatus.optimal:
        return Colors.green;
    }
  }
}

class Crop {
  final String id;
  String name;
  String field;
  double area;
  String stage;
  int day;
  String device;
  double water;
  double pesticide;
  double moisture;
  double nutrients;
  String status;
  String plantingDate;

  Crop({
    required this.id,
    required this.name,
    required this.field,
    required this.area,
    required this.stage,
    required this.day,
    required this.device,
    required this.water,
    required this.pesticide,
    required this.moisture,
    required this.nutrients,
    required this.status,
    required this.plantingDate,
  });
}

class DeviceInfo {
  final String id;
  String name;
  String mac;
  List<String> sensors;
  String connection;
  String address;
  int signal;
  bool online;

  DeviceInfo({
    required this.id,
    required this.name,
    required this.mac,
    required this.sensors,
    required this.connection,
    required this.address,
    required this.signal,
    required this.online,
  });
}

class AlertRule {
  final String id;
  String severity;
  String message;

  AlertRule({required this.id, required this.severity, required this.message});
}
