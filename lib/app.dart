import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'routing/app_router.dart';
import 'presentation/widgets/app_background.dart';

class BusTimerApp extends ConsumerWidget {
  const BusTimerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'BusTimer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) =>
          AppBackground(child: child ?? const SizedBox.shrink()),
      locale: const Locale('zh', 'HK'),
      supportedLocales: const [Locale('zh', 'HK')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
