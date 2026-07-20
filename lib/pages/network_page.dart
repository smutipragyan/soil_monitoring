import 'package:flutter/material.dart';
import '../app_state.dart';

class NetworkPage extends StatelessWidget {
  final AppState state;
  final VoidCallback onUpdate;

  const NetworkPage({super.key, required this.state, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final active = _networkInfo(state.activeNetwork);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Network',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text('ESP32 connectivity', style: TextStyle(color: muted)),
          const SizedBox(height: 18),
          Text(
            'Tap a network to toggle. Only one active at a time.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          ..._networkOptions.map((network) {
            final isActive = state.activeNetwork == network.name;
            return _NetworkTile(
              info: network,
              isActive: isActive,
              onChanged: () {
                if (!isActive) {
                  state.toggleNetwork(network.name);
                  onUpdate();
                }
              },
            );
          }),
          const SizedBox(height: 8),
          _ActiveInterfaceCard(
            info: active,
            bluetoothStatus: state.bluetoothStatus,
            lastBluetoothMessage: state.lastBluetoothMessage,
            wifiStatus: state.wifiStatus,
            wifiAddress: state.selectedWifiAddress,
            deviceCount: _activeDeviceCount(
              state.activeNetwork,
              state.selectedBluetoothDevice,
              state.selectedWifiAddress,
            ),
            devices: _activeDevices(
              state.activeNetwork,
              state.selectedBluetoothDevice,
              state.selectedBluetoothAddress,
              state.selectedWifiAddress,
            ),
          ),
        ],
      ),
    );
  }
}

const _networkOptions = [
  _NetworkInfo(
    name: 'Wi-Fi',
    subtitle: 'SERVER-ISDR • 192.168.31.50',
    icon: Icons.wifi,
    color: Colors.blue,
    details: {
      'Interface': 'Wi-Fi 802.11n',
      'IP address': '192.168.31.50',
      'Signal': '-52 dBm',
      'Data rate': '24 Mbps',
    },
  ),
  _NetworkInfo(
    name: 'Bluetooth',
    subtitle: 'BLE 5.0 • Short range',
    icon: Icons.bluetooth,
    color: Colors.indigo,
    details: {
      'Protocol': 'Bluetooth LE 5.0',
      'Range': '~100 m',
      'Paired devices': '0',
    },
  ),
  _NetworkInfo(
    name: 'LoRa',
    subtitle: '915 MHz • SF10',
    icon: Icons.settings_input_antenna,
    color: Colors.purple,
    details: {
      'Frequency': '915 MHz',
      'Range': '~15 km',
      'Spreading factor': 'SF10',
      'TX power': '14 dBm',
    },
  ),
];

_NetworkInfo _networkInfo(String name) {
  return _networkOptions.firstWhere(
    (network) => network.name == name,
    orElse: () => _networkOptions.first,
  );
}

int _activeDeviceCount(
  String activeNetwork,
  String? bluetoothDevice,
  String wifiAddress,
) {
  return switch (activeNetwork) {
    'Bluetooth' => bluetoothDevice == null ? 0 : 1,
    'Wi-Fi' => wifiAddress.isEmpty ? 0 : 1,
    'LoRa' => 1,
    _ => 2,
  };
}

List<MapEntry<String, String>> _activeDevices(
  String activeNetwork,
  String? bluetoothDevice,
  String? bluetoothAddress,
  String wifiAddress,
) {
  return switch (activeNetwork) {
    'Bluetooth' =>
      bluetoothDevice == null
          ? const []
          : [MapEntry(bluetoothDevice, bluetoothAddress ?? 'Bluetooth')],
    'Wi-Fi' =>
      wifiAddress.isEmpty
          ? const []
          : [MapEntry('ESP32_WaterMonitor', wifiAddress)],
    'LoRa' => const [MapEntry('ESP32-Weather-03', '0x3E00')],
    _ => const [
      MapEntry('ESP32-FieldA-01', '192.168.1.42'),
      MapEntry('ESP32-FieldB-02', '192.168.1.45'),
    ],
  };
}

class _NetworkInfo {
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Map<String, String> details;

  const _NetworkInfo({
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.details,
  });
}

class _NetworkTile extends StatelessWidget {
  final _NetworkInfo info;
  final bool isActive;
  final VoidCallback onChanged;

  const _NetworkTile({
    required this.info,
    required this.isActive,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: isActive
          ? scheme.primaryContainer.withValues(alpha: 0.38)
          : scheme.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: isActive ? scheme.primary : scheme.outlineVariant,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onChanged,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: info.color.withValues(alpha: 0.12),
                    child: Icon(info.icon, color: info.color, size: 19),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          info.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          info.subtitle,
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatusPill(
                    label: isActive ? 'On' : 'Off',
                    color: isActive ? info.color : Colors.grey,
                  ),
                  Switch(
                    value: isActive,
                    activeThumbColor: scheme.primary,
                    onChanged: (_) => onChanged(),
                  ),
                ],
              ),
              if (isActive) ...[
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 6),
                ...info.details.entries.map(
                  (entry) => _DetailRow(entry.key, entry.value),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveInterfaceCard extends StatelessWidget {
  final _NetworkInfo info;
  final String bluetoothStatus;
  final String? lastBluetoothMessage;
  final String wifiStatus;
  final String wifiAddress;
  final int deviceCount;
  final List<MapEntry<String, String>> devices;

  const _ActiveInterfaceCard({
    required this.info,
    required this.bluetoothStatus,
    required this.lastBluetoothMessage,
    required this.wifiStatus,
    required this.wifiAddress,
    required this.deviceCount,
    required this.devices,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Active Interface',
              style: TextStyle(
                color: muted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _StatusPill(label: info.name, color: info.color),
                const SizedBox(width: 8),
                Expanded(child: Text('$deviceCount device(s) connected')),
              ],
            ),
            const SizedBox(height: 12),
            if (devices.isEmpty)
              Text('No matched devices yet', style: TextStyle(color: muted))
            else
              ...devices.map((device) => _DetailRow(device.key, device.value)),
            if (info.name == 'Bluetooth') ...[
              const SizedBox(height: 8),
              const Divider(height: 1),
              _DetailRow('Status', bluetoothStatus),
              _DetailRow('Last ESP data', lastBluetoothMessage ?? 'Waiting...'),
            ],
            if (info.name == 'Wi-Fi') ...[
              const SizedBox(height: 8),
              const Divider(height: 1),
              _DetailRow('Status', wifiStatus),
              _DetailRow('ESP32 IP', wifiAddress),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.55)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(color: muted, fontSize: 12)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
