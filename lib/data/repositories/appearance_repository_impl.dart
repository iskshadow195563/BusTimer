import 'dart:io';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/background_crop_preset.dart';
import '../../domain/repositories/appearance_repository.dart';
import '../services/background_image_service.dart';

class AppearanceRepositoryImpl implements AppearanceRepository {
  AppearanceRepositoryImpl({
    required BackgroundImageService imageService,
    Future<SharedPreferences> Function()? preferences,
  }) : _imageService = imageService,
       _preferences = preferences ?? SharedPreferences.getInstance;

  static const _backgroundPathKey = 'appearance_background_path';
  static const _cropPresetKey = 'appearance_crop_preset';

  final BackgroundImageService _imageService;
  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<AppearanceSettings> load() async {
    final prefs = await _preferences();
    var backgroundPath = prefs.getString(_backgroundPathKey);
    if (backgroundPath != null && !await File(backgroundPath).exists()) {
      await prefs.remove(_backgroundPathKey);
      backgroundPath = null;
    }
    String? pending;
    String? warning;
    try {
      pending = await _imageService.recoverLostImage();
    } on BackgroundImageException catch (error) {
      warning = error.message;
    }
    return AppearanceSettings(
      backgroundPath: backgroundPath,
      pendingImagePath: pending,
      warningMessage: warning,
      cropPreset: BackgroundCropPreset.fromStorage(
        prefs.getString(_cropPresetKey),
      ),
    );
  }

  @override
  Future<String?> pickBackground() => _imageService.pickFromGallery();

  @override
  Future<String?> prepareCurrentForRecrop() async {
    final current = (await _preferences()).getString(_backgroundPathKey);
    if (current == null) return null;
    return _imageService.copyForRecrop(current);
  }

  @override
  Future<String> saveBackground(
    Uint8List croppedImage, {
    required BackgroundCropPreset preset,
    required double screenAspectRatio,
  }) async {
    final prefs = await _preferences();
    final previous = prefs.getString(_backgroundPathKey);
    final previousPreset = prefs.getString(_cropPresetKey);
    final next = await _imageService.saveCroppedImage(
      croppedImage,
      screenAspectRatio: screenAspectRatio,
    );
    try {
      final pathSaved = await prefs.setString(_backgroundPathKey, next);
      final presetSaved = await prefs.setString(_cropPresetKey, preset.name);
      if (!pathSaved || !presetSaved) {
        throw const BackgroundImageException('未能保存背景設定，原有背景沒有變更。');
      }
    } on Object {
      if (previous == null) {
        await prefs.remove(_backgroundPathKey);
      } else {
        await prefs.setString(_backgroundPathKey, previous);
      }
      if (previousPreset == null) {
        await prefs.remove(_cropPresetKey);
      } else {
        await prefs.setString(_cropPresetKey, previousPreset);
      }
      await _imageService.deleteFile(next);
      rethrow;
    }
    if (previous != next) await _imageService.deleteFile(previous);
    return next;
  }

  @override
  Future<void> discardPending(String? path) => _imageService.deleteFile(path);

  @override
  Future<void> removeBackground() async {
    final prefs = await _preferences();
    final previous = prefs.getString(_backgroundPathKey);
    await prefs.remove(_backgroundPathKey);
    await _imageService.deleteFile(previous);
  }
}
