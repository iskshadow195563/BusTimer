import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/bus_route.dart';
import '../../data/models/bus_stop.dart';

class RouteSchematicCard extends StatefulWidget {
  const RouteSchematicCard({
    required this.route,
    required this.stops,
    required this.selectedStopId,
    super.key,
  });

  final BusRoute route;
  final List<BusStop> stops;
  final String? selectedStopId;

  @override
  State<RouteSchematicCard> createState() => _RouteSchematicCardState();
}

class _RouteSchematicCardState extends State<RouteSchematicCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.aqua,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.map_rounded,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '路線示意圖',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${widget.route.originTc} → ${widget.route.destinationTc}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _expanded ? '收起' : '展開',
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: const Icon(Icons.keyboard_arrow_down_rounded),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                    child: Column(
                      children: [
                        Container(
                          height: 220,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [AppColors.mint, AppColors.ivory],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.line),
                          ),
                          child: CustomPaint(
                            painter: RouteSchematicPainter(
                              stops: widget.stops,
                              selectedStopId: widget.selectedStopId,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '按官方車站座標繪製，僅供路線位置參考',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class RouteSchematicPainter extends CustomPainter {
  RouteSchematicPainter({required this.stops, required this.selectedStopId});

  final List<BusStop> stops;
  final String? selectedStopId;

  @override
  void paint(Canvas canvas, Size size) {
    final valid = stops
        .where((stop) => stop.latitude != 0 && stop.longitude != 0)
        .toList();
    if (valid.isEmpty) return;
    final minLat = valid.map((s) => s.latitude).reduce(math.min);
    final maxLat = valid.map((s) => s.latitude).reduce(math.max);
    final minLng = valid.map((s) => s.longitude).reduce(math.min);
    final maxLng = valid.map((s) => s.longitude).reduce(math.max);
    const padding = 28.0;

    Offset point(BusStop stop) {
      final lngRange = math.max(maxLng - minLng, 0.0001);
      final latRange = math.max(maxLat - minLat, 0.0001);
      return Offset(
        padding +
            ((stop.longitude - minLng) / lngRange) * (size.width - padding * 2),
        padding +
            ((maxLat - stop.latitude) / latRange) * (size.height - padding * 2),
      );
    }

    final path = Path()..moveTo(point(valid.first).dx, point(valid.first).dy);
    for (final stop in valid.skip(1)) {
      final p = point(stop);
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    for (final stop in valid) {
      final selected = stop.id == selectedStopId;
      canvas.drawCircle(
        point(stop),
        selected ? 8 : 4,
        Paint()..color = selected ? AppColors.primaryDark : Colors.white,
      );
      canvas.drawCircle(
        point(stop),
        selected ? 8 : 4,
        Paint()
          ..color = AppColors.primaryDark
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(RouteSchematicPainter oldDelegate) =>
      oldDelegate.selectedStopId != selectedStopId ||
      oldDelegate.stops != stops;
}
