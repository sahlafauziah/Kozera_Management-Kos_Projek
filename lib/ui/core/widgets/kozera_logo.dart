import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class KozeraLogo extends StatelessWidget {
  const KozeraLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: AppColors.magenta.withValues(alpha: 0.25),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ShaderMask(
        shaderCallback: (rect) => AppColors.heroGradient.createShader(rect),
        child: Icon(Icons.home_rounded, size: size * 0.62, color: Colors.white),
      ),
    );
  }
}
