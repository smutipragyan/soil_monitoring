import 'package:flutter/material.dart';
import '../app_state.dart';

class SettingsPage extends StatelessWidget {
  final AppState state;
  final VoidCallback onUpdate;
  final VoidCallback onReset;

  const SettingsPage({
    super.key,
    required this.state,
    required this.onUpdate,
    required this.onReset,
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
            'Settings',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Customize polling, retention and reset dashboard data.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<String>(
            initialValue: state.pollingInterval,
            decoration: const InputDecoration(labelText: 'Polling interval'),
            items: ['5 seconds', '10 seconds', '30 seconds', '60 seconds']
                .map(
                  (value) => DropdownMenuItem(value: value, child: Text(value)),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                state.setPollingInterval(value);
                onUpdate();
              }
            },
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<String>(
            initialValue: state.retention,
            decoration: const InputDecoration(labelText: 'Data retention'),
            items: ['7 days', '30 days', '90 days']
                .map(
                  (value) => DropdownMenuItem(value: value, child: Text(value)),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                state.setRetention(value);
                onUpdate();
              }
            },
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () {
              onReset();
              onUpdate();
            },
            icon: const Icon(Icons.delete_outline),
            label: const Text('Clear all dashboard data'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
          ),
          const SizedBox(height: 28),
          const Text(
            'About',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          _detailRow(context, 'Version', '1.0.0'),
          _detailRow(context, 'Build', '2026.05.13'),
          _detailRow(context, 'App', 'AgroSphere Flutter'),
        ],
      ),
    );
  }

  Widget _detailRow(BuildContext context, String label, String value) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: muted)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
