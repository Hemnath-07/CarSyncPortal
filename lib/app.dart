import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';

class CarSyncApp extends ConsumerWidget {
  const CarSyncApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeControllerProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      themeMode: themeState.themeMode,
      theme: AppTheme.buildTheme(
        accent: themeState.accent,
        brightness: Brightness.light,
      ),
      darkTheme: AppTheme.buildTheme(
        accent: themeState.accent,
        brightness: Brightness.dark,
      ),
      routerConfig: router,
    );
  }
}
