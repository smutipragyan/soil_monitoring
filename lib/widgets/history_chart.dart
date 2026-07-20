import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class HistoryChart extends StatelessWidget {
  final String sensorId;
  final String title;
  final String unit;
  final double currentValue;
  final List<double> values;
  final Color color;
  final DateTime? lastUpdated;
  final bool isLive;

  const HistoryChart({
    super.key,
    required this.sensorId,
    required this.title,
    required this.unit,
    required this.currentValue,
    required this.values,
    required this.color,
    required this.lastUpdated,
    required this.isLive,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final visibleValues = values.where((value) => !value.isNaN).toList();
    final hasData = visibleValues.isNotEmpty;
    final latest = currentValue.isNaN
        ? (hasData ? visibleValues.last : double.nan)
        : currentValue;
    final profile = _SensorProfile.forSensor(sensorId, color, unit);
    final chartMinY = profile.minY;
    final dataMax = hasData ? visibleValues.reduce(math.max) : profile.minY;
    final chartMaxY = math.max(profile.maxY, dataMax + profile.yPadding);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: theme.brightness == Brightness.dark
          ? const Color(0xFF121D17)
          : scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${values.length} telemetry points',
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      latest.isNaN ? 'N/A' : _formatValue(latest, unit),
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: latest.isNaN ? scheme.onSurfaceVariant : color,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _StatusBadge(isLive: isLive),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedOpacity(
              opacity: isLive ? 1 : 0.58,
              duration: const Duration(milliseconds: 250),
              child: SizedBox(
                height: 176,
                child: hasData
                    ? LineChart(
                        _chartData(
                          context,
                          profile,
                          visibleValues,
                          chartMinY,
                          chartMaxY,
                        ),
                        duration: const Duration(milliseconds: 550),
                        curve: Curves.easeOutCubic,
                      )
                    : const _EmptyChartState(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _chartData(
    BuildContext context,
    _SensorProfile profile,
    List<double> visibleValues,
    double minY,
    double maxY,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final spots = [
      for (var i = 0; i < visibleValues.length; i++)
        FlSpot(i.toDouble(), visibleValues[i]),
    ];
    final maxX = math.max(visibleValues.length - 1, 1).toDouble();
    final gapStart = math.max(maxX - 1.15, 0).toDouble();

    return LineChartData(
      minX: 0,
      maxX: maxX,
      minY: minY,
      maxY: maxY,
      clipData: const FlClipData.all(),
      backgroundColor: Colors.transparent,
      rangeAnnotations: RangeAnnotations(
        horizontalRangeAnnotations: profile.thresholds
            .map(
              (zone) => HorizontalRangeAnnotation(
                y1: zone.start,
                y2: zone.end,
                color: zone.color.withValues(alpha: 0.10),
              ),
            )
            .toList(),
        verticalRangeAnnotations: isLive
            ? const []
            : [
                VerticalRangeAnnotation(
                  x1: gapStart,
                  x2: maxX,
                  color: scheme.errorContainer.withValues(alpha: 0.20),
                ),
              ],
      ),
      extraLinesData: ExtraLinesData(
        verticalLines: isLive
            ? const []
            : [
                VerticalLine(
                  x: gapStart,
                  color: scheme.error.withValues(alpha: 0.55),
                  strokeWidth: 1,
                  dashArray: [5, 5],
                ),
              ],
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (value) => FlLine(
          color: scheme.outlineVariant.withValues(alpha: 0.34),
          strokeWidth: 0.8,
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border(
          left: BorderSide(color: scheme.outlineVariant),
          bottom: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        leftTitles: AxisTitles(
          axisNameWidget: Text(
            unit.isEmpty ? 'value' : unit,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 11),
          ),
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 44,
            interval: profile.yInterval,
            getTitlesWidget: (value, meta) {
              return Text(
                _compactAxisValue(value, unit),
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 10),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          axisNameWidget: Text(
            'time',
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 11),
          ),
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            interval: math
                .max((visibleValues.length / 3).floor(), 1)
                .toDouble(),
            getTitlesWidget: (value, meta) {
              final index = value.round();
              if (index < 0 || index >= visibleValues.length) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _timeLabel(index, visibleValues.length),
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              );
            },
          ),
        ),
      ),
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipColor: (_) => scheme.inverseSurface,
          getTooltipItems: (spots) => spots.map((spot) {
            return LineTooltipItem(
              '${_formatValue(spot.y, unit)}\n${_timeLabel(spot.x.round(), visibleValues.length)}',
              TextStyle(color: scheme.onInverseSurface, fontSize: 12),
            );
          }).toList(),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          preventCurveOverShooting: true,
          color: color,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: visibleValues.length <= 16,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: index == visibleValues.length - 1 ? 3.5 : 2.2,
                color: color,
                strokeWidth: 2,
                strokeColor: scheme.surface,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: 0.34),
                color.withValues(alpha: 0.04),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _timeLabel(int index, int count) {
    final anchor = lastUpdated ?? DateTime.now();
    final timestamp = anchor.subtract(Duration(minutes: count - index - 1));
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _LivePulseDot extends StatefulWidget {
  final bool isLive;

  const _LivePulseDot({required this.isLive});

  @override
  State<_LivePulseDot> createState() => _LivePulseDotState();
}

class _LivePulseDotState extends State<_LivePulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isLive ? Colors.greenAccent : Colors.grey;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final pulse = widget.isLive ? _controller.value : 0.0;
        return Container(
          width: 16,
          height: 16,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.10 * (1 - pulse)),
          ),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
        );
      },
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isLive;

  const _StatusBadge({required this.isLive});

  @override
  Widget build(BuildContext context) {
    final color = isLive ? Colors.greenAccent.shade400 : Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LivePulseDot(isLive: isLive),
          const SizedBox(width: 5),
          Text(
            isLive ? 'LIVE' : 'OFFLINE',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChartState extends StatelessWidget {
  const _EmptyChartState();

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Center(
      child: Text(
        'Waiting for telemetry',
        style: TextStyle(color: muted, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _SensorProfile {
  final double minY;
  final double maxY;
  final double yInterval;
  final double yPadding;
  final List<_ThresholdZone> thresholds;

  const _SensorProfile({
    required this.minY,
    required this.maxY,
    required this.yInterval,
    required this.yPadding,
    required this.thresholds,
  });

  factory _SensorProfile.forSensor(String id, Color accent, String unit) {
    switch (id) {
      case 'moisture':
        return _SensorProfile(
          minY: 0,
          maxY: 100,
          yInterval: 25,
          yPadding: 8,
          thresholds: const [
            _ThresholdZone(0, 35, Color(0xFFE53935)),
            _ThresholdZone(35, 50, Color(0xFFFDD835)),
            _ThresholdZone(50, 100, Color(0xFF43A047)),
          ],
        );
      case 'temp':
        return _SensorProfile(
          minY: 0,
          maxY: 50,
          yInterval: 10,
          yPadding: 4,
          thresholds: const [
            _ThresholdZone(0, 32, Color(0xFF43A047)),
            _ThresholdZone(32, 38, Color(0xFFFF9800)),
            _ThresholdZone(38, 50, Color(0xFFE53935)),
          ],
        );
      case 'ph':
        return _SensorProfile(
          minY: 0,
          maxY: 14,
          yInterval: 2,
          yPadding: 1,
          thresholds: const [
            _ThresholdZone(0, 5.8, Color(0xFFE53935)),
            _ThresholdZone(5.8, 6.3, Color(0xFFFDD835)),
            _ThresholdZone(6.3, 7.5, Color(0xFF43A047)),
            _ThresholdZone(7.5, 8.2, Color(0xFFFDD835)),
            _ThresholdZone(8.2, 14, Color(0xFFE53935)),
          ],
        );
      default:
        return _SensorProfile(
          minY: 0,
          maxY: unit == '%' ? 100 : 1000,
          yInterval: unit == '%' ? 25 : 250,
          yPadding: 8,
          thresholds: [_ThresholdZone(0, unit == '%' ? 100 : 1000, accent)],
        );
    }
  }
}

class _ThresholdZone {
  final double start;
  final double end;
  final Color color;

  const _ThresholdZone(this.start, this.end, this.color);
}

String _formatValue(double value, String unit) {
  if (value.isNaN) return 'N/A';
  final precision = unit == 'lux' ? 0 : 1;
  return '${value.toStringAsFixed(precision)}$unit';
}

String _compactAxisValue(double value, String unit) {
  if (unit == 'lux' && value >= 1000) {
    return '${(value / 1000).toStringAsFixed(1)}k';
  }
  if (unit == '%') return '${value.toStringAsFixed(0)}%';
  return value.toStringAsFixed(value >= 10 ? 0 : 1);
}
