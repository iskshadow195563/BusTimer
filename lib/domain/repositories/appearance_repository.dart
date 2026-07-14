import 'dart:typed_data';

import '../models/background_crop_preset.dart';

class AppearanceSettings {
  const AppearanceSettings({
    required this.cropPreset,
    this.backgroundPath,
    this.pendingImagePath,
    this.warningMessage,
  });

  final String? backgroundPath;
  final String? pendingImagePath;
  final String? warningMessage;
  final BackgroundCropPreset cropPreset;
}

abstract interface class AppearanceRepository {
  Future<AppearanceSettings> load();

  Future<String?> pickBackground();

  Future<String?> prepareCurrentForRecrop();

  Future<String> saveBackground(
    Uint8List croppedImage, {
    required BackgroundCropPreset preset,
    required double screenAspectRatio,
  });

  Future<void> discardPending(String? path);

  Future<void> removeBackground();
}
