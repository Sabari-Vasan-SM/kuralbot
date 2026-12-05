import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralbot/app/router/app_router.dart';
import 'package:kuralbot/app/theme/app_theme.dart';
import 'package:kuralbot/features/settings/providers/settings_providers.dart';

class KuralBotApp extends ConsumerWidget {
  const KuralBotApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(settingsProvider).themeMode;
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'KuralBot',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
