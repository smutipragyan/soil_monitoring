import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';

class DevicesPage extends StatelessWidget {
  final AppState state;
  final VoidCallback onUpdate;
  final ValueChanged<DeviceInfo> onAddDevice;

  const DevicesPage({
    super.key,
    required this.state,
    required this.onUpdate,
    required this.onAddDevice,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Devices',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Manage ESP32 devices, connection status and active sensors.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 18),

          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Register device'),
            onPressed: () => _showAddDevice(context),
          ),

          const SizedBox(height: 18),

          Expanded(
            child: ListView.builder(
              itemCount: state.devices.length,
              itemBuilder: (context, index) {
                final device = state.devices[index];

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                device.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),

                            Chip(
                              label: Text(
                                device.online ? 'Online' : 'Offline',
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                              backgroundColor: device.online
                                  ? Colors.green
                                  : Colors.grey,
                            ),

                            PopupMenuButton<_DeviceAction>(
                              tooltip: 'Device actions',
                              onSelected: (action) {
                                switch (action) {
                                  case _DeviceAction.edit:
                                    _showAddDevice(
                                      context,
                                      device: device,
                                    );
                                    break;

                                  case _DeviceAction.delete:
                                    _confirmDelete(context, device);
                                    break;
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: _DeviceAction.edit,
                                  child: ListTile(
                                    leading: Icon(Icons.edit_outlined),
                                    title: Text('Edit'),
                                  ),
                                ),
                                PopupMenuItem(
                                  value: _DeviceAction.delete,
                                  child: ListTile(
                                    leading: Icon(Icons.delete_outline),
                                    title: Text('Delete'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Text(
                          '${device.connection} • ${device.address}',
                          style: TextStyle(color: muted),
                        ),

                        const SizedBox(height: 10),

                        Wrap(
                          spacing: 8,
                          children: device.sensors.map((sensor) {
                            return Chip(
                              label: Text(sensor),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAddDevice(
    BuildContext context, {
    DeviceInfo? device,
  }) {
    final nameController =
        TextEditingController(text: device?.name);

    final macController =
        TextEditingController(text: device?.mac);

    final addressController =
        TextEditingController(text: device?.address);

    final connectionOptions = [
      'Wi-Fi',
      'Bluetooth',
      'LoRa',
    ];

    String connectionValue =
        device?.connection ?? connectionOptions.first;

    final sensorOptions = [
      'Soil',
      'Temp',
      'Humidity',
      'Light',
      'Wind',
      'Rain',
      'Pressure',
    ];

    final selectedSensors = <String>{
      ...(device?.sensors ?? ['Soil', 'Temp']),
    };

    final editing = device != null;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final keyboard =
                MediaQuery.viewInsetsOf(context).bottom;

            final muted =
                Theme.of(context).colorScheme.onSurfaceVariant;

            return SafeArea(
              child: AnimatedPadding(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                padding: EdgeInsets.only(bottom: keyboard),

                child: FractionallySizedBox(
                  heightFactor: keyboard > 0 ? 0.86 : null,

                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      20,
                      20,
                      20,
                    ),

                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Text(
                          editing
                              ? 'Edit device'
                              : 'Register ESP32',

                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Device name',
                          ),
                        ),

                        const SizedBox(height: 10),

                        TextField(
                          controller: macController,
                          decoration: const InputDecoration(
                            labelText: 'MAC address',
                          ),
                        ),

                        const SizedBox(height: 10),

                        TextField(
                          controller: addressController,
                          decoration: const InputDecoration(
                            labelText: 'IP / address',
                          ),
                        ),

                        const SizedBox(height: 10),

                        DropdownButtonFormField<String>(
                          initialValue: connectionValue,

                          items: connectionOptions.map((option) {
                            return DropdownMenuItem(
                              value: option,
                              child: Text(option),
                            );
                          }).toList(),

                          onChanged: (value) {
                            if (value != null) {
                              setModalState(() {
                                connectionValue = value;
                              });
                            }
                          },

                          decoration: const InputDecoration(
                            labelText: 'Connection',
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          'Sensors',
                          style: TextStyle(
                            fontSize: 14,
                            color: muted,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Wrap(
                          spacing: 8,
                          runSpacing: 8,

                          children:
                              sensorOptions.map((sensor) {
                            final selected =
                                selectedSensors.contains(sensor);

                            return ChoiceChip(
                              label: Text(sensor),
                              selected: selected,

                              onSelected: (enabled) {
                                setModalState(() {
                                  if (enabled) {
                                    selectedSensors.add(sensor);
                                  } else {
                                    selectedSensors.remove(sensor);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 18),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: const Text('Cancel'),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  final name =
                                      nameController.text.trim();

                                  final mac =
                                      macController.text.trim();

                                  final address =
                                      addressController.text.trim();

                                  if (name.isEmpty ||
                                      mac.isEmpty ||
                                      address.isEmpty ||
                                      selectedSensors.isEmpty) {
                                    return;
                                  }

                                  final saved = DeviceInfo(
                                    id:
                                        device?.id ??
                                        DateTime.now()
                                            .millisecondsSinceEpoch
                                            .toString(),

                                    name: name,
                                    mac: mac,
                                    sensors:
                                        selectedSensors.toList(),

                                    connection: connectionValue,
                                    address: address,

                                    signal:
                                        device?.signal ?? -65,

                                    online:
                                        device?.online ?? true,
                                  );

                                  if (editing) {
                                    state.updateDevice(saved);
                                  } else {
                                    onAddDevice(saved);
                                  }

                                  Navigator.of(context).pop();
                                  WidgetsBinding.instance.addPostFrameCallback((_) => onUpdate());
                                },
                                child: Text(
                                  editing
                                      ? 'Save'
                                      : 'Register',
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    ).then((_) async {
      // FIXED: wait for bottom sheet animation
      await Future.delayed(
        const Duration(milliseconds: 300),
      );

      nameController.dispose();
      macController.dispose();
      addressController.dispose();
    });
  }

  Future<void> _confirmDelete(
    BuildContext context,
    DeviceInfo device,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) => AlertDialog(
        title: const Text('Delete device?'),

        content: Text(
          'Remove ${device.name} from device list?',
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Cancel'),
          ),

          FilledButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    state.deleteDevice(device.id);

    onUpdate();
  }
}

enum _DeviceAction {
  edit,
  delete,
}