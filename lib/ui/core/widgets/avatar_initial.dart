import 'package:flutter/material.dart';

class AvatarInitial extends StatelessWidget {
  const AvatarInitial({super.key, required this.name, this.size = 48});

  final String name;
  final double size;

  static const _palettes = [
    [Color(0xFFF9A8D4), Color(0xFFD8B4FE)],
    [Color(0xFFFBCFE8), Color(0xFFC4B5FD)],
    [Color(0xFFFDA4AF), Color(0xFFF0ABFC)],
    [Color(0xFFA5B4FC), Color(0xFFF9A8D4)],
  ];

  @override
  Widget build(BuildContext context) {
    final seed = name.codeUnits.fold<int>(0, (a, b) => a + b);
    final colors = _palettes[seed % _palettes.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.4,
        ),
      ),
    );
  }
}
