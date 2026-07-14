import 'package:bustimer/core/theme/app_theme.dart';
import 'package:bustimer/data/models/bus_operator.dart';
import 'package:bustimer/data/models/bus_route.dart';
import 'package:bustimer/presentation/widgets/route_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('路線卡片顯示真實資料欄位', (tester) async {
    const route = BusRoute(
      id: 'KMB|66X|O|1',
      routeNumber: '66X',
      operator: BusOperator.kmb,
      bound: 'O',
      serviceType: 1,
      originTc: '屯門（大興邨）',
      destinationTc: '奧運站',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: RouteCard(
            route: route,
            isFavorite: false,
            onTap: () {},
            onFavorite: () {},
          ),
        ),
      ),
    );

    expect(find.text('66X'), findsOneWidget);
    expect(find.text('九巴'), findsOneWidget);
    expect(find.text('屯門（大興邨）'), findsOneWidget);
    expect(find.text('奧運站'), findsOneWidget);
    expect(find.byTooltip('加入收藏'), findsOneWidget);
  });
}
