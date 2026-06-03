import 'package:flutter/material.dart';
import 'package:ridetrack/utils/app_colors.dart';

class FloatingShapes extends StatelessWidget {
  const FloatingShapes({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -40,
          right: -20,
          child: _GlowCircle(color: AppColors.brandSecondary, size: 140),
        ),
        Positioned(
          top: 120,
          left: -30,
          child: _GlowCircle(color: AppColors.brandAccent, size: 120),
        ),
        Positioned(
          bottom: -30,
          right: -10,
          child: _GlowCircle(color: AppColors.brandPrimary, size: 160),
        ),
      ],
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final Color color;
  final double size;

  const _GlowCircle({
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(0.35),
            color.withOpacity(0.08),
            Colors.transparent,
          ],
          stops: const [0.2, 0.6, 1.0],
        ),
      ),
    );
  }
}
