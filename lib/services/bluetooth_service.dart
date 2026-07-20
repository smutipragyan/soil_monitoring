import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class BluetoothDeviceInfo {
  final String name;
  final String address;

  const BluetoothDeviceInfo({required this.name, required this.address});

  factory BluetoothDeviceInfo.fromMap(Map<dynamic, dynamic> map) {
    return BluetoothDeviceInfo(
      name: (map['name'] as String?)?.trim().isNotEmpty == true
          ? map['name'] as String
          : 'Unknown device',
      address: map['address'] as String? ?? '',
    );
  }
}

class BluetoothService {
  static const _channel = MethodChannel('agrosphere/bluetooth');
  static const _stream = EventChannel('agrosphere/bluetooth_stream');

  Stream<String> get messages {
    return _stream
        .receiveBroadcastStream()
        .where((event) => event is String)
        .cast<String>();
  }

  Future<bool> requestEnable() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    final enabled = await _channel.invokeMethod<bool>('requestEnable');
    return enabled ?? false;
  }

  Future<List<BluetoothDeviceInfo>> pairedDevices() async {
    if (defaultTargetPlatform != TargetPlatform.android) return const [];
    final devices = await _channel.invokeMethod<List<dynamic>>('pairedDevices');
    return (devices ?? const [])
        .whereType<Map<dynamic, dynamic>>()
        .map(BluetoothDeviceInfo.fromMap)
        .toList();
  }

  Future<List<BluetoothDeviceInfo>> availableDevices() async {
    if (defaultTargetPlatform != TargetPlatform.android) return const [];
    final devices = await _channel.invokeMethod<List<dynamic>>(
      'availableDevices',
    );
    return (devices ?? const [])
        .whereType<Map<dynamic, dynamic>>()
        .map(BluetoothDeviceInfo.fromMap)
        .toList();
  }

  Future<bool> connectToDevice(String address) async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    final connected = await _channel.invokeMethod<bool>('connectToDevice', {
      'address': address,
    });
    return connected ?? false;
  }

  Future<void> disconnect() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    await _channel.invokeMethod<void>('disconnect');
  }
}
