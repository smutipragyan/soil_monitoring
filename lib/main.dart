import 'dart:async';

import 'package:flutter/material.dart';
import 'app_state.dart';
import 'pages/crops_page.dart';
import 'pages/devices_page.dart';
import 'pages/home_page.dart';
import 'pages/network_page.dart';
import 'pages/settings_page.dart';
import 'services/bluetooth_service.dart';
import 'services/wifi_service.dart';

void main() {
  runApp(const AgroSphereApp());
}

class AgroSphereApp extends StatefulWidget {
  const AgroSphereApp({super.key});

  @override
  State<AgroSphereApp> createState() => _AgroSphereAppState();
}

class _AgroSphereAppState extends State<AgroSphereApp> {
  final AppState state = AppState();
  final BluetoothService _bluetoothService = BluetoothService();
  final WifiService _wifiService = WifiService();
  int currentIndex = 0;
  ThemeMode _themeMode = ThemeMode.system;
  Timer? _timer;
  Timer? _bluetoothReconnectTimer;
  StreamSubscription<String>? _bluetoothSubscription;
  bool _bluetoothConnectInProgress = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bluetoothReconnectTimer?.cancel();
    _bluetoothSubscription?.cancel();
    _bluetoothService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pageWidgets = [
      HomePage(
        state: state,
        onUpdate: _refresh,
        onToggleIrrigation: () {
          state.toggleIrrigation();
          _sendWifiData();
          _refresh();
        },
      ),
      CropsPage(
        state: state,
        onUpdate: _refresh,
        onAddCrop: (crop) {
          state.addCrop(crop);
        },
      ),
      NetworkPage(state: state, onUpdate: _refresh),
      DevicesPage(
        state: state,
        onUpdate: _refresh,
        onAddDevice: (device) {
          state.addDevice(device);
        },
      ),
      SettingsPage(
        state: state,
        onUpdate: _refresh,
        onReset: () {
          state.reset();
        },
      ),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AgroSphere',
      themeMode: _themeMode,
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      home: Builder(
        builder: (context) {
          return Scaffold(
            drawer: _AppDrawer(
              themeMode: _themeMode,
              wifiAddress: state.selectedWifiAddress,
              onWifiSelected: () => _showWifiSettings(context),
              onBluetoothSelected: () => _showBluetoothStartupPrompt(context),
              onThemeSelected: (mode) => setState(() => _themeMode = mode),
            ),
            appBar: AppBar(
              leading: Builder(
                builder: (context) => IconButton(
                  tooltip: 'Menu',
                  icon: const Icon(Icons.menu),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
              title: const Text('AgroSphere'),
            ),
            body: pageWidgets[currentIndex],
            bottomNavigationBar: NavigationBar(
              selectedIndex: currentIndex,
              onDestinationSelected: (index) =>
                  setState(() => currentIndex = index),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.grass), label: 'Crops'),
                NavigationDestination(icon: Icon(Icons.wifi), label: 'Network'),
                NavigationDestination(
                  icon: Icon(Icons.devices),
                  label: 'Devices',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings),
                  label: 'Settings',
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  ThemeData _buildLightTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: Colors.green.shade700,
      brightness: Brightness.light,
    );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF3F6F9),
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    const seed = Color(0xFF6FCA8D);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ).copyWith(
          surface: const Color(0xFF18211B),
          surfaceContainerHighest: const Color(0xFF243127),
          primary: const Color(0xFF8EDBA5),
          secondary: const Color(0xFF9FB8A7),
        );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF101611),
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primaryContainer,
        labelStyle: TextStyle(color: scheme.onSurface),
        secondaryLabelStyle: TextStyle(color: scheme.onPrimaryContainer),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
      ),
      dialogTheme: DialogThemeData(backgroundColor: scheme.surface),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: scheme.surface),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
      ),
    );
  }

  Future<void> _showBluetoothStartupPrompt(BuildContext context) async {
    final enabled = await _bluetoothService.requestEnable();
    if (!mounted || !context.mounted) return;

    if (!enabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bluetooth was not enabled.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Scanning nearby Bluetooth devices...')),
    );

    final devices = await _bluetoothService.availableDevices();

    if (!mounted || !context.mounted) return;

    if (devices.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(Icons.bluetooth_disabled, color: Colors.grey),
            title: const Text('No Bluetooth devices found'),
            content: const Text(
              'Make sure your ESP32 Bluetooth is on and discoverable, then try again.',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
      return;
    }

    final selected = await showDialog<BluetoothDeviceInfo>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Select Bluetooth device'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: devices.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, index) {
                final device = devices[index];
                return ListTile(
                  leading: const Icon(Icons.bluetooth),
                  title: Text(device.name),
                  subtitle: device.address.isEmpty
                      ? null
                      : Text(device.address),
                  onTap: () => Navigator.pop(dialogContext, device),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );

    if (selected == null || !mounted || !context.mounted) return;

    setState(() {
      state.selectedBluetoothDevice = selected.name;
      state.selectedBluetoothAddress = selected.address;
      state.setBluetoothStatus('Connecting...');
      state.markAllSensorsUnavailable();
      state.toggleNetwork('Bluetooth');
      currentIndex = 0;
    });

    _listenForSoilMoisture();
    await _connectSelectedBluetoothDevice(context: context, notify: true);
  }

  Future<void> _connectSelectedBluetoothDevice({
    BuildContext? context,
    bool notify = false,
  }) async {
    final address = state.selectedBluetoothAddress;
    final name = state.selectedBluetoothDevice ?? 'ESP device';
    if (address == null || address.isEmpty || _bluetoothConnectInProgress) {
      return;
    }

    _bluetoothConnectInProgress = true;
    _bluetoothReconnectTimer?.cancel();

    if (mounted) {
      setState(() {
        state.setBluetoothStatus('Connecting...');
        state.markAllSensorsUnavailable();
      });
    }

    final connected = await _bluetoothService.connectToDevice(address);
    _bluetoothConnectInProgress = false;
    if (!mounted) return;

    if (connected) {
      setState(() {
        state.setBluetoothStatus('Connected');
      });
      if (notify && context != null && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Reading live data from $name')));
      }
      return;
    }

    setState(() {
      state.setBluetoothStatus('Connection failed - retrying');
      state.markAllSensorsUnavailable();
    });

    if (notify && context != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not connect to $name')));
    }

    _scheduleBluetoothReconnect();
  }

  void _scheduleBluetoothReconnect() {
    if (!mounted || state.selectedBluetoothAddress == null) return;
    if (_bluetoothReconnectTimer?.isActive == true) return;

    _bluetoothReconnectTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted || state.selectedBluetoothAddress == null) {
        _bluetoothReconnectTimer?.cancel();
        return;
      }
      _connectSelectedBluetoothDevice();
    });
  }

  void _listenForSoilMoisture() {
    _bluetoothSubscription?.cancel();
    _bluetoothSubscription = _bluetoothService.messages.listen((message) {
      final trimmed = message.trim();
      if (trimmed.isEmpty || !mounted) return;

      if (trimmed.toLowerCase().startsWith('connected:')) {
        _bluetoothReconnectTimer?.cancel();
        setState(() {
          state.setBluetoothStatus('Connected');
          state.setBluetoothMessage(trimmed);
          state.markAllSensorsUnavailable();
        });
        return;
      }

      if (trimmed.toLowerCase().startsWith('error:')) {
        setState(() {
          state.setBluetoothStatus(trimmed);
          state.setBluetoothMessage(trimmed);
          state.markAllSensorsUnavailable();
        });
        _scheduleBluetoothReconnect();
        return;
      }

      if (trimmed.toLowerCase().startsWith('disconnected')) {
        setState(() {
          state.setBluetoothStatus('Disconnected');
          state.setBluetoothMessage(trimmed);
          state.markAllSensorsUnavailable();
        });
        _scheduleBluetoothReconnect();
        return;
      }

      setState(() {
        state.setBluetoothMessage(trimmed);
      });

      final readings = _parseSensorReadings(message);
      if (readings.isEmpty || !mounted) return;

      setState(() {
        for (final entry in readings.entries) {
          state.updateSensorReading(entry.key, entry.value);
        }
        state.setBluetoothStatus('Live data received');
      });
      _sendWifiData(extra: readings);
      _bluetoothReconnectTimer?.cancel();
    });
  }

  Map<String, double> _parseSensorReadings(String message) {
    final lower = message.toLowerCase();
    if (lower.startsWith('connected:') || lower.startsWith('error:')) {
      return const {};
    }

    final readings = <String, double>{};
    final keyedPattern = RegExp(
      r'(moisture|soil|temp|temperature|humidity|light|lux|ph|tds|ec)\s*["=:\- ]+\s*(-?\d+(?:\.\d+)?)',
    );

    for (final match in keyedPattern.allMatches(lower)) {
      final id = _sensorIdForKey(match.group(1) ?? '');
      final value = double.tryParse(match.group(2) ?? '');
      if (id != null && value != null) readings[id] = value;
    }

    if (readings.isNotEmpty) return readings;

    final genericNumber = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(lower);
    final value = double.tryParse(genericNumber?.group(0) ?? '');
    if (value != null) {
      readings['moisture'] = value;
    }
    return readings;
  }

  String? _sensorIdForKey(String key) {
    return switch (key) {
      'moisture' || 'soil' => 'moisture',
      'temp' || 'temperature' => 'temp',
      'humidity' => 'humidity',
      'light' || 'lux' => 'light',
      'ph' => 'ph',
      'tds' || 'ec' => 'tds',
      _ => null,
    };
  }

  Future<void> _showWifiSettings(BuildContext context) async {
    final controller = TextEditingController(text: state.selectedWifiAddress);
    final ip = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.wifi, color: Colors.blue),
        title: const Text('Wi-Fi Settings'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'ESP32 IP address'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    await Future.delayed(const Duration(milliseconds: 300));
    controller.dispose();
    if (ip == null || ip.isEmpty || !mounted) return;
    setState(() {
      state.setWifiAddress(ip);
      state.setWifiStatus('Ready');
      state.toggleNetwork('Wi-Fi');
      currentIndex = 0;
    });
  }

  void _sendWifiData({Map<String, double> extra = const {}}) {
    if (state.activeNetwork != 'Wi-Fi') return;
    final payload = {
      'irrigation': state.irrigationActive,
      'sensors': {
        for (final s in state.sensors) s.id: s.value.isNaN ? null : s.value,
      },
      if (extra.isNotEmpty) 'latest': extra,
    };
    for (final device in state.devices.where(
      (d) => d.connection == 'Wi-Fi' && d.online,
    )) {
      unawaited(_wifiService.send(device.address, payload));
    }
  }

  void _refresh() {
    setState(() {});
  }
}

class _AppDrawer extends StatelessWidget {
  final ThemeMode themeMode;
  final String wifiAddress;
  final VoidCallback onWifiSelected;
  final VoidCallback onBluetoothSelected;
  final ValueChanged<ThemeMode> onThemeSelected;

  const _AppDrawer({
    required this.themeMode,
    required this.wifiAddress,
    required this.onWifiSelected,
    required this.onBluetoothSelected,
    required this.onThemeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const DrawerHeader(
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'AgroSphere',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.wifi),
              title: const Text('Wi-Fi'),
              subtitle: Text('ESP32 $wifiAddress'),
              onTap: () async {
                Navigator.pop(context);
                await Future.delayed(const Duration(milliseconds: 300));
                onWifiSelected();
              },
            ),
            ListTile(
              leading: const Icon(Icons.bluetooth),
              title: const Text('Bluetooth'),
              onTap: () async {
                Navigator.pop(context);
                await Future.delayed(const Duration(milliseconds: 300));
                onBluetoothSelected();
              },
            ),
            ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Theme'),
              subtitle: Text(_themeModeLabel(themeMode)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                _showThemePicker(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showThemePicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ListTile(
                  leading: Icon(Icons.palette_outlined),
                  title: Text(
                    'Theme',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                _ThemeMenuItem(
                  label: 'System default',
                  icon: Icons.brightness_auto,
                  selected: themeMode == ThemeMode.system,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    onThemeSelected(ThemeMode.system);
                  },
                ),
                _ThemeMenuItem(
                  label: 'Light',
                  icon: Icons.light_mode,
                  selected: themeMode == ThemeMode.light,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    onThemeSelected(ThemeMode.light);
                  },
                ),
                _ThemeMenuItem(
                  label: 'Dark',
                  icon: Icons.dark_mode,
                  selected: themeMode == ThemeMode.dark,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    onThemeSelected(ThemeMode.dark);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _themeModeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'System default',
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
    };
  }
}

class _ThemeMenuItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeMenuItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: selected ? const Icon(Icons.check) : null,
      onTap: onTap,
    );
  }
}
