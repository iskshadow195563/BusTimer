import 'package:bustimer/core/utils/eta_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 7, 11, 9);

  test('格式化一般分鐘 ETA', () {
    expect(formatEta(now.add(const Duration(minutes: 3)), now: now), '3 分鐘');
  });

  test('一分鐘內顯示即將到站', () {
    expect(formatEta(now.add(const Duration(seconds: 45)), now: now), '即將到站');
  });

  test('空值及已過期 ETA 使用明確狀態而非橫線', () {
    expect(formatEta(null, now: now), '官方暫未提供');
    expect(
      formatEta(now.subtract(const Duration(minutes: 2)), now: now),
      '官方時間已失效',
    );
  });
}
