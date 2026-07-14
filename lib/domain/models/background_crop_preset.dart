import 'package:flutter/widgets.dart';

enum BackgroundCropPreset {
  screen('螢幕比例'),
  ratio9x16('9:16'),
  ratio3x4('3:4'),
  square('1:1'),
  free('自由');

  const BackgroundCropPreset(this.label);

  final String label;

  double? aspectRatioFor(Size screenSize) => switch (this) {
    BackgroundCropPreset.screen => screenSize.width / screenSize.height,
    BackgroundCropPreset.ratio9x16 => 9 / 16,
    BackgroundCropPreset.ratio3x4 => 3 / 4,
    BackgroundCropPreset.square => 1,
    BackgroundCropPreset.free => null,
  };

  static BackgroundCropPreset fromStorage(String? value) => values.firstWhere(
    (preset) => preset.name == value,
    orElse: () => BackgroundCropPreset.screen,
  );
}
