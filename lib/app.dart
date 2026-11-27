import 'package:flutter/material.dart';

import 'ui/core/theme/app_theme.dart';
import 'ui/splash/splash_screen.dart';

class KozeraApp extends StatelessWidget {
  const KozeraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KOZERA',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const SplashScreen(),
    );
  }
}
