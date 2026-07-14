import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../providers/view_model_providers.dart';

class AppBackground extends ConsumerWidget {
  const AppBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backgroundPath = ref.watch(
      appearanceViewModelProvider.select((state) => state.backgroundPath),
    );
    final pixelWidth =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(720, 1440);
    final hasImage =
        backgroundPath != null && File(backgroundPath).existsSync();

    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          layoutBuilder: (currentChild, previousChildren) => Stack(
            fit: StackFit.expand,
            children: [...previousChildren, ?currentChild],
          ),
          child: hasImage
              ? SizedBox.expand(
                  key: ValueKey(backgroundPath),
                  child: Image.file(
                    File(backgroundPath),
                    fit: BoxFit.cover,
                    cacheWidth: pixelWidth,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, _, _) => const _DefaultBackground(),
                  ),
                )
              : const _DefaultBackground(key: ValueKey('default-background')),
        ),
        child,
      ],
    );
  }
}

class _DefaultBackground extends StatelessWidget {
  const _DefaultBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0, 0.32, 1],
            colors: [Color(0xFF69D6DB), AppColors.ivory, AppColors.mint],
          ),
        ),
      ),
    );
  }
}
