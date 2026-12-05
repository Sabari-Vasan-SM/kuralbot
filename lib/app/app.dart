import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralbot/app/router/app_router.dart';
import 'package:kuralbot/app/theme/app_theme.dart';
import 'package:kuralbot/core/widgets/variable_blur.dart';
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
      builder: (context, child) {
        final topPadding = MediaQuery.paddingOf(context).top;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final tint = isDark
            ? Theme.of(context).colorScheme.surface
            : AppTheme.mintWash;

        return Stack(
          children: [
            ?child,
            if (topPadding > 0)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: topPadding + 10,
                child: RepaintBoundary(
                  child: VariableBlur(
                    direction: VariableBlurDirection.down,
                    maximumBlurRadius: 14,
                    blurMaximumRadiusInset: 0.45,
                    dimmingTintColor: tint,
                    dimmingAlpha: 0.68,
                    dimmingFullColorInset: 0.45,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
