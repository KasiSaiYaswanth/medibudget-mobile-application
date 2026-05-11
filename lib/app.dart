import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/config/app_theme.dart';
import 'core/config/router.dart';
import 'core/constants/app_strings.dart';

/// MediBudget — Root Application Widget
/// Configures theming, routing, and responsive scaling
class MediBudgetApp extends ConsumerStatefulWidget {
  const MediBudgetApp({super.key});

  @override
  ConsumerState<MediBudgetApp> createState() => _MediBudgetAppState();
}

class _MediBudgetAppState extends ConsumerState<MediBudgetApp> {
  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return ScreenUtilInit(
      designSize: const Size(393, 852), // iPhone 15 Pro reference
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp.router(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,

          // ── Theming ──
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system, // respects user system preference

          // ── Routing ──
          routerConfig: router,
        );
      },
    );
  }
}
