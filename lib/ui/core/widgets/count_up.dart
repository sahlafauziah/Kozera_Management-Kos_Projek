import 'package:flutter/material.dart';

/// Angka dengan animasi count-up.
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    this.style,
    this.formatter,
    this.duration = const Duration(milliseconds: 900),
  });

  final int value;
  final TextStyle? style;
  final String Function(int)? formatter;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final fmt = formatter ?? (int n) => '$n';
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(fmt(v.round()), style: style),
    );
  }
}
