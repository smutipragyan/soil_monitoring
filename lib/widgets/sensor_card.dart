import 'package:flutter/material.dart';
import '../models.dart';

class SensorCard extends StatelessWidget {
  final SensorData sensor;
  final DateTime? lastUpdated;

  const SensorCard({
    super.key,
    required this.sensor,
    required this.lastUpdated,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isOffline = sensor.value.isNaN;
    final accent = _sensorAccent(sensor.id, sensor.statusColor);
    final reading = isOffline
        ? 'N/A'
        : sensor.value.toStringAsFixed(sensor.unit == 'lux' || sensor.unit == 'ppm' ? 0 : 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 180;

        return Container(
          padding: EdgeInsets.all(compact ? 11 : 13),
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark
                ? const Color(0xFF121D17)
                : scheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: scheme.shadow.withValues(
                  alpha: theme.brightness == Brightness.dark ? 0.16 : 0.035,
                ),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: compact ? 16 : 18,
                    backgroundColor: accent.withValues(alpha: 0.15),
                    child: Icon(
                      sensor.icon,
                      color: accent,
                      size: compact ? 18 : 20,
                    ),
                  ),
                  SizedBox(width: compact ? 6 : 8),
                  Expanded(
                    child: Text(
                      sensor.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 11 : 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        reading,
                        style: TextStyle(
                          fontSize: compact ? 23 : 25,
                          fontWeight: FontWeight.w900,
                          color: isOffline ? scheme.onSurfaceVariant : accent,
                        ),
                      ),
                    ),
                  ),
                  if (!isOffline && sensor.unit.isNotEmpty) ...[
                    const SizedBox(width: 3),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        sensor.unit,
                        style: TextStyle(
                          fontSize: compact ? 12 : 13,
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: compact ? 5 : 8),
              _StatusLine(isOffline: isOffline, compact: compact),
              SizedBox(height: compact ? 4 : 6),
              Text(
                'Updated ${_relativeTime(lastUpdated)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: compact ? 10 : 11,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatusLine extends StatelessWidget {
  final bool isOffline;
  final bool compact;

  const _StatusLine({required this.isOffline, required this.compact});

  @override
  Widget build(BuildContext context) {
    final color = isOffline ? Colors.grey : Colors.greenAccent.shade400;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.42)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 6 : 7,
            height: compact ? 6 : 7,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          SizedBox(width: compact ? 4 : 6),
          Text(
            isOffline ? 'OFFLINE' : 'LIVE',
            style: TextStyle(
              color: color,
              fontSize: compact ? 9 : 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

Color _sensorAccent(String id, Color fallback) {
  switch (id) {
    case 'moisture':
      return const Color(0xFF00A6C8);
    case 'temp':
      return const Color(0xFFFF8A00);
    case 'ph':
      return const Color(0xFF9C27B0);
    case 'tds':
      return const Color(0xFF00796B);
    default:
      return fallback;
  }
}

String _relativeTime(DateTime? timestamp) {
  if (timestamp == null) return 'never';
  final elapsed = DateTime.now().difference(timestamp);
  if (elapsed.inSeconds < 45) return 'just now';
  if (elapsed.inMinutes < 60) return '${elapsed.inMinutes} min ago';
  if (elapsed.inHours < 24) return '${elapsed.inHours} hr ago';
  return '${elapsed.inDays} d ago';
}
