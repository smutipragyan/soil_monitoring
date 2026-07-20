import 'package:flutter/material.dart';
import '../app_state.dart';
import '../widgets/history_chart.dart';
import '../widgets/sensor_card.dart';

class HomePage extends StatelessWidget {
  final AppState state;
  final VoidCallback onUpdate;
  final VoidCallback onToggleIrrigation;

  const HomePage({
    super.key,
    required this.state,
    required this.onUpdate,
    required this.onToggleIrrigation,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.count(
            crossAxisCount: 2, crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.02,
            children: state.sensors.map((sensor) {
              return SensorCard(
                sensor: sensor,
                lastUpdated: state.sensorUpdatedAt[sensor.id],
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Card(
            shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Irrigation', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),),
                  const SizedBox(height: 8),
                  Text(state.irrigationActive ? 'Irrigation is running' : 'Idle',style: TextStyle(color: muted),),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          onToggleIrrigation();
                          onUpdate();
                        },
                        icon: Icon(state.irrigationActive ? Icons.pause: Icons.water_drop,),
                        label: Text(state.irrigationActive ? 'Stop' : 'Start'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text('Publish irrigation commands to farm gateway when connected.', style: TextStyle(color: muted),),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Sensor History — Last readings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),),
          const SizedBox(height: 12),
          HistoryChart(
            sensorId: 'moisture',title: 'Soil moisture',unit: '%',
            currentValue: state.sensorById('moisture').value,
            values: state.moistureHistory,
            color: const Color(0xFF00A6C8),
            lastUpdated: state.sensorUpdatedAt['moisture'],
            isLive: !state.sensorById('moisture').value.isNaN,
          ),
          HistoryChart(
            sensorId: 'temp', title: 'Temperature', unit: '°C',
            currentValue: state.sensorById('temp').value,
            values: state.tempHistory,
            color: const Color(0xFFFF8A00),
            lastUpdated: state.sensorUpdatedAt['temp'],
            isLive: !state.sensorById('temp').value.isNaN,
          ),
          HistoryChart(
            sensorId: 'ph',title: 'pH',unit: '',
            currentValue: state.sensorById('ph').value,
            values: state.phHistory,
            color: const Color(0xFF9C27B0),
            lastUpdated: state.sensorUpdatedAt['ph'],
            isLive: !state.sensorById('ph').value.isNaN,
          ),
          const SizedBox(height: 8),
          const Text('Alerts',style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),),
          const SizedBox(height: 10),
          Column(
            children: state.alerts.map((alert) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: alert.severity == 'Warning'? Colors.orange.withValues(alpha: 0.20)
                      : scheme.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: alert.severity == 'Warning'? Colors.orange.withValues(alpha: 0.34)
                        : scheme.primary.withValues(alpha: 0.24),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 14, horizontal: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(alert.message,style: const TextStyle(fontWeight: FontWeight.w500),),
                    ),
                    Text(
                      alert.severity,style: TextStyle(
                        color: alert.severity == 'Warning'? Colors.orange.shade700: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
