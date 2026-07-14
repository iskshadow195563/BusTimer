import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../providers/view_model_providers.dart';

class BackgroundSettingsSheet extends ConsumerWidget {
  const BackgroundSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appearanceViewModelProvider);
    final notifier = ref.read(appearanceViewModelProvider.notifier);
    final path = state.backgroundPath;
    final hasBackground = path != null && File(path).existsSync();

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text('自訂背景', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 5),
            const Text(
              '相片只會保存在這部裝置，並套用到首頁及路線詳情頁。',
              style: TextStyle(color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: 16),
            Container(
              height: 144,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.aqua,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.line),
              ),
              child: hasBackground
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(File(path), fit: BoxFit.cover),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0x7700A7B5), Color(0x55FFF9EF)],
                            ),
                          ),
                        ),
                        const Center(
                          child: Text(
                            '目前背景預覽',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              shadows: [Shadow(blurRadius: 8)],
                            ),
                          ),
                        ),
                      ],
                    )
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.wallpaper_rounded,
                          size: 38,
                          color: AppColors.primaryDark,
                        ),
                        SizedBox(height: 8),
                        Text('目前使用青綠漸層背景'),
                      ],
                    ),
            ),
            if (state.errorMessage != null) ...[
              const SizedBox(height: 12),
              _ErrorMessage(message: state.errorMessage!),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: state.isProcessing
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      notifier.pickBackground();
                    },
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('從相片選擇'),
            ),
            if (hasBackground) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: state.isProcessing
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        notifier.prepareCurrentForRecrop();
                      },
                icon: const Icon(Icons.crop_rounded),
                label: const Text('重新裁剪'),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: state.isProcessing
                    ? null
                    : () async {
                        await notifier.removeBackground();
                        if (context.mounted) Navigator.of(context).pop();
                      },
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('移除背景'),
              ),
            ],
            if (state.isProcessing) ...[
              const SizedBox(height: 14),
              const LinearProgressIndicator(minHeight: 2),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warningContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.primaryDark),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}
