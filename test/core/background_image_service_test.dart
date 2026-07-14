import 'dart:typed_data';

import 'package:bustimer/data/services/background_image_service.dart';
import 'package:bustimer/domain/models/background_crop_preset.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image_lib;

void main() {
  test('提供螢幕、固定及自由五種裁剪模式', () {
    const screen = Size(390, 844);
    expect(BackgroundCropPreset.values, hasLength(5));
    expect(
      BackgroundCropPreset.screen.aspectRatioFor(screen),
      closeTo(390 / 844, 0.000001),
    );
    expect(BackgroundCropPreset.ratio9x16.aspectRatioFor(screen), 9 / 16);
    expect(BackgroundCropPreset.ratio3x4.aspectRatioFor(screen), 3 / 4);
    expect(BackgroundCropPreset.square.aspectRatioFor(screen), 1);
    expect(BackgroundCropPreset.free.aspectRatioFor(screen), isNull);
  });

  test('背景輸出尺寸按比例限制為 1440 短邊及 2560 長邊', () {
    expect(BackgroundImageService.targetPixelSize(9 / 16), (
      width: 1440,
      height: 2560,
    ));
    expect(BackgroundImageService.targetPixelSize(3 / 4), (
      width: 1440,
      height: 1920,
    ));
    expect(BackgroundImageService.targetPixelSize(1), (
      width: 1440,
      height: 1440,
    ));
    expect(BackgroundImageService.targetPixelSize(16 / 9), (
      width: 2560,
      height: 1440,
    ));
    expect(BackgroundImageService.targetPixelSize(4), (
      width: 2560,
      height: 640,
    ));
  });

  test('過小裁剪圖片會放大並輸出 JPEG', () async {
    final source = image_lib.Image(width: 12, height: 12);
    source.clear(image_lib.ColorRgb8(0, 167, 181));
    final bytes = Uint8List.fromList(image_lib.encodePng(source));

    final normalized = await BackgroundImageService.normalizeCroppedImage(
      bytes,
      screenAspectRatio: 9 / 16,
    );
    final decoded = image_lib.decodeJpg(normalized);

    expect(decoded, isNotNull);
    expect(decoded!.width, 1440);
    expect(decoded.height, 1440);
    expect(normalized.take(2), [0xFF, 0xD8]);
  });

  test('損壞圖片不會產生背景輸出', () {
    expect(
      () => BackgroundImageService.normalizeCroppedImage(
        Uint8List.fromList([1, 2, 3]),
        screenAspectRatio: 9 / 16,
      ),
      throwsA(isA<BackgroundImageException>()),
    );
  });
}
