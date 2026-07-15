import 'package:bustimer/core/constants/app_constants.dart';
import 'package:bustimer/core/theme/app_theme.dart';
import 'package:bustimer/presentation/screens/about_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('關於頁顯示私隱政策、資料來源及非官方聲明', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const AboutScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('關於與私隱'), findsOneWidget);
    expect(find.text('非官方應用程式聲明'), findsOneWidget);
    expect(find.text('資料來源'), findsOneWidget);
    expect(find.text(privacyPolicyUrl), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('聯絡方式'),
      400,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('私隱政策'), findsOneWidget);
    expect(find.textContaining(privacyContactEmail), findsOneWidget);
    expect(find.textContaining('不設帳戶、廣告、分析或追蹤服務'), findsOneWidget);
  });
}
