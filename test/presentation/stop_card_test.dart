import 'package:bustimer/core/theme/app_theme.dart';
import 'package:bustimer/data/models/bus_stop.dart';
import 'package:bustimer/presentation/widgets/stop_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('官方沒有 ETA 時顯示明確狀態而非橫杠', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: StopCard(
            stop: const BusStop(
              id: 'TM946',
              nameTc: '大興總站',
              sequence: 1,
              latitude: 22.402,
              longitude: 113.971,
            ),
            expanded: true,
            eta: const [],
            isEtaLoading: false,
            isEtaRetrying: false,
            noEtaAvailable: true,
            isNearest: true,
            distanceMeters: 42,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('官方暫未提供到站時間'), findsOneWidget);
    expect(find.textContaining('不會估算或偽造班次'), findsOneWidget);
    expect(find.text('--'), findsNothing);
    expect(find.text('距離最近 · 約 42 米'), findsOneWidget);
  });

  testWidgets('首次 ETA 空白時顯示正在自動重刷新', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: StopCard(
            stop: const BusStop(
              id: 'TM946',
              nameTc: '大興總站',
              sequence: 1,
              latitude: 22.402,
              longitude: 113.971,
            ),
            expanded: true,
            eta: const [],
            isEtaLoading: true,
            isEtaRetrying: true,
            noEtaAvailable: false,
            isNearest: false,
            distanceMeters: null,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('正在再次向官方刷新'), findsOneWidget);
    expect(find.textContaining('自動重試一次'), findsOneWidget);
    expect(find.text('--'), findsNothing);
  });
}
