import 'dart:typed_data';

import 'package:flutter_riverpod/legacy.dart';

import '../../data/services/background_image_service.dart';
import '../../domain/models/background_crop_preset.dart';
import '../../domain/repositories/appearance_repository.dart';

class AppearanceState {
  const AppearanceState({
    this.cropPreset = BackgroundCropPreset.screen,
    this.isLoading = true,
    this.isProcessing = false,
    this.backgroundPath,
    this.pendingImagePath,
    this.errorMessage,
  });

  final String? backgroundPath;
  final String? pendingImagePath;
  final BackgroundCropPreset cropPreset;
  final bool isLoading;
  final bool isProcessing;
  final String? errorMessage;

  AppearanceState copyWith({
    String? backgroundPath,
    String? pendingImagePath,
    BackgroundCropPreset? cropPreset,
    bool? isLoading,
    bool? isProcessing,
    String? errorMessage,
    bool clearBackground = false,
    bool clearPending = false,
    bool clearError = false,
  }) {
    return AppearanceState(
      backgroundPath: clearBackground
          ? null
          : backgroundPath ?? this.backgroundPath,
      pendingImagePath: clearPending
          ? null
          : pendingImagePath ?? this.pendingImagePath,
      cropPreset: cropPreset ?? this.cropPreset,
      isLoading: isLoading ?? this.isLoading,
      isProcessing: isProcessing ?? this.isProcessing,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class AppearanceViewModel extends StateNotifier<AppearanceState> {
  AppearanceViewModel({required AppearanceRepository repository})
    : _repository = repository,
      super(const AppearanceState()) {
    load();
  }

  final AppearanceRepository _repository;

  Future<void> load() async {
    try {
      final settings = await _repository.load();
      state = state.copyWith(
        backgroundPath: settings.backgroundPath,
        pendingImagePath: settings.pendingImagePath,
        cropPreset: settings.cropPreset,
        isLoading: false,
        errorMessage: settings.warningMessage,
        clearBackground: settings.backgroundPath == null,
        clearPending: settings.pendingImagePath == null,
        clearError: settings.warningMessage == null,
      );
    } on BackgroundImageException catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.message);
    } on Object {
      state = state.copyWith(isLoading: false, errorMessage: '未能讀取背景設定。');
    }
  }

  Future<void> pickBackground() async {
    if (state.isProcessing) return;
    state = state.copyWith(isProcessing: true, clearError: true);
    try {
      final pending = await _repository.pickBackground();
      state = state.copyWith(
        pendingImagePath: pending,
        isProcessing: false,
        clearPending: pending == null,
      );
    } on BackgroundImageException catch (error) {
      state = state.copyWith(isProcessing: false, errorMessage: error.message);
    } on Object {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: '未能選擇背景相片，請稍後再試。',
      );
    }
  }

  Future<void> prepareCurrentForRecrop() async {
    if (state.isProcessing || state.backgroundPath == null) return;
    state = state.copyWith(isProcessing: true, clearError: true);
    try {
      final pending = await _repository.prepareCurrentForRecrop();
      state = state.copyWith(
        pendingImagePath: pending,
        isProcessing: false,
        clearPending: pending == null,
      );
    } on BackgroundImageException catch (error) {
      state = state.copyWith(isProcessing: false, errorMessage: error.message);
    } on Object {
      state = state.copyWith(isProcessing: false, errorMessage: '未能重新開啟背景圖片。');
    }
  }

  Future<bool> saveCroppedBackground(
    Uint8List bytes, {
    required BackgroundCropPreset preset,
    required double screenAspectRatio,
  }) async {
    if (state.isProcessing) return false;
    final pending = state.pendingImagePath;
    state = state.copyWith(isProcessing: true, clearError: true);
    try {
      final saved = await _repository.saveBackground(
        bytes,
        preset: preset,
        screenAspectRatio: screenAspectRatio,
      );
      await _repository.discardPending(pending);
      state = state.copyWith(
        backgroundPath: saved,
        cropPreset: preset,
        isProcessing: false,
        clearPending: true,
        clearError: true,
      );
      return true;
    } on BackgroundImageException catch (error) {
      state = state.copyWith(isProcessing: false, errorMessage: error.message);
    } on Object {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: '未能保存背景圖片，原有背景沒有變更。',
      );
    }
    return false;
  }

  Future<void> discardPending() async {
    final pending = state.pendingImagePath;
    state = state.copyWith(clearPending: true, clearError: true);
    await _repository.discardPending(pending);
  }

  Future<void> removeBackground() async {
    if (state.isProcessing) return;
    state = state.copyWith(isProcessing: true, clearError: true);
    try {
      await _repository.removeBackground();
      state = state.copyWith(
        isProcessing: false,
        clearBackground: true,
        clearError: true,
      );
    } on Object {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: '未能移除背景圖片，請稍後再試。',
      );
    }
  }

  void clearError() {
    if (state.errorMessage != null) state = state.copyWith(clearError: true);
  }
}
