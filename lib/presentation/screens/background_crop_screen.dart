import 'dart:io';
import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/background_crop_preset.dart';
import '../providers/view_model_providers.dart';
import '../widgets/status_panel.dart';

class BackgroundCropScreen extends ConsumerStatefulWidget {
  const BackgroundCropScreen({super.key});

  @override
  ConsumerState<BackgroundCropScreen> createState() =>
      _BackgroundCropScreenState();
}

class _BackgroundCropScreenState extends ConsumerState<BackgroundCropScreen> {
  final CropController _controller = CropController();
  late final Future<Uint8List>? _imageBytes;
  late BackgroundCropPreset _preset;
  bool _isCropping = false;
  bool _cropReady = false;
  bool _allowPop = false;

  @override
  void initState() {
    super.initState();
    final state = ref.read(appearanceViewModelProvider);
    _preset = state.cropPreset;
    final pending = state.pendingImagePath;
    _imageBytes = pending == null ? null : File(pending).readAsBytes();
  }

  Future<void> _leave() async {
    if (_allowPop) return;
    await ref.read(appearanceViewModelProvider.notifier).discardPending();
    if (!mounted) return;
    setState(() => _allowPop = true);
    Navigator.of(context).pop();
  }

  void _selectPreset(BackgroundCropPreset preset) {
    setState(() => _preset = preset);
    _controller.aspectRatio = preset.aspectRatioFor(MediaQuery.sizeOf(context));
  }

  Future<void> _handleCropped(CropResult result) async {
    switch (result) {
      case CropSuccess(:final croppedImage):
        final screenSize = MediaQuery.sizeOf(context);
        final saved = await ref
            .read(appearanceViewModelProvider.notifier)
            .saveCroppedBackground(
              croppedImage,
              preset: _preset,
              screenAspectRatio: screenSize.width / screenSize.height,
            );
        if (!mounted) return;
        if (saved) {
          setState(() {
            _allowPop = true;
            _isCropping = false;
          });
          Navigator.of(context).pop();
        } else {
          setState(() => _isCropping = false);
          final error = ref.read(appearanceViewModelProvider).errorMessage;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(error ?? '未能保存背景圖片，請重新嘗試。')));
        }
      case CropFailure():
        if (!mounted) return;
        setState(() => _isCropping = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('裁剪失敗，請調整裁剪範圍後再試。')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final processing = ref.watch(
      appearanceViewModelProvider.select((state) => state.isProcessing),
    );
    final screenSize = MediaQuery.sizeOf(context);
    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('裁剪背景圖片'),
          actions: [
            TextButton(
              onPressed: _isCropping || processing || !_cropReady
                  ? null
                  : () {
                      setState(() => _isCropping = true);
                      _controller.crop();
                    },
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('套用'),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: _imageBytes == null
            ? StatusPanel(
                icon: Icons.image_not_supported_outlined,
                title: '沒有待裁剪圖片',
                message: '請返回首頁並重新選擇背景相片。',
                actionLabel: '返回',
                onAction: _leave,
              )
            : Column(
                children: [
                  Expanded(
                    child: FutureBuilder<Uint8List>(
                      future: _imageBytes,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return StatusPanel(
                            icon: Icons.broken_image_outlined,
                            title: '未能讀取圖片',
                            message: '圖片檔案已損壞或不存在，請重新選擇。',
                            actionLabel: '返回',
                            onAction: _leave,
                          );
                        }
                        final bytes = snapshot.data;
                        if (bytes == null) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Crop(
                              image: bytes,
                              controller: _controller,
                              aspectRatio: _preset.aspectRatioFor(screenSize),
                              initialRectBuilder:
                                  InitialRectBuilder.withSizeAndRatio(
                                    size: 0.9,
                                    aspectRatio: _preset.aspectRatioFor(
                                      screenSize,
                                    ),
                                  ),
                              onCropped: _handleCropped,
                              onStatusChanged: (status) {
                                final ready = status == CropStatus.ready;
                                if (ready != _cropReady && mounted) {
                                  setState(() => _cropReady = ready);
                                }
                              },
                              interactive: true,
                              baseColor: AppColors.ink,
                              maskColor: Colors.black.withValues(alpha: 0.58),
                              radius: 18,
                              progressIndicator: const Center(
                                child: CircularProgressIndicator(),
                              ),
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      16,
                      14,
                      16,
                      MediaQuery.paddingOf(context).bottom + 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.ivory.withValues(alpha: 0.94),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '裁剪比例',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final preset
                                  in BackgroundCropPreset.values) ...[
                                ChoiceChip(
                                  label: Text(preset.label),
                                  selected: _preset == preset,
                                  onSelected:
                                      _isCropping || processing || !_cropReady
                                      ? null
                                      : (_) => _selectPreset(preset),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          '可拖曳裁剪框、移動或縮放圖片；小圖套用時會放大至背景尺寸。',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
        bottomSheet: _isCropping || processing
            ? const LinearProgressIndicator(minHeight: 3)
            : null,
      ),
    );
  }
}
