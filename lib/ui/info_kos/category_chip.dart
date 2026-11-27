import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

({Color bg, Color fg, IconData icon}) kategoriStyle(String kategori) {
  switch (kategori) {
    case 'Pembayaran':
      return (bg: AppColors.mint, fg: AppColors.mintDark, icon: Icons.payments_rounded);
    case 'Peraturan':
      return (bg: AppColors.peach, fg: AppColors.peachDark, icon: Icons.gavel_rounded);
    case 'Fasilitas':
      return (bg: AppColors.sky, fg: AppColors.skyDark, icon: Icons.chair_rounded);
    default:
      return (bg: AppColors.lavender, fg: AppColors.magenta, icon: Icons.campaign_rounded);
  }
}

class CategoryChip extends StatelessWidget {
  const CategoryChip(this.kategori, {super.key});

  final String kategori;

  @override
  Widget build(BuildContext context) {
    final s = kategoriStyle(kategori);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: s.bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(s.icon, size: 14, color: s.fg),
          const SizedBox(width: 5),
          Text(
            kategori,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: s.fg,
            ),
          ),
        ],
      ),
    );
  }
}
