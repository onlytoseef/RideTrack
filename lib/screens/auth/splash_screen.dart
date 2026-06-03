import 'package:flutter/material.dart';
import 'package:ridetrack/core/app_routes.dart';
import 'package:ridetrack/utils/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final AnimationController _loopController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat();

  late final Animation<double> _scale = CurvedAnimation(
    parent: _logoController,
    curve: Curves.easeOutBack,
  );
  late final Animation<double> _pulse = CurvedAnimation(
    parent: _loopController,
    curve: Curves.easeInOut,
  );
  @override
  void initState() {
    super.initState();
    _logoController.forward();
    Future.delayed(const Duration(milliseconds: 1900), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _loopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.brandPrimary,
              AppColors.brandSecondary,
              AppColors.brandAccent,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -60,
              child: _SoftGlow(size: 200, opacity: 0.25),
            ),
            Positioned(
              bottom: -100,
              left: -80,
              child: _SoftGlow(size: 220, opacity: 0.18),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: _scale,
                    child: _GlassLogo(pulse: _pulse),
                  ),
                  const SizedBox(height: 28),
                  AnimatedBuilder(
                    animation: _loopController,
                    builder: (context, _) {
                      return SizedBox(
                        height: 90,
                        width: 220,
                        child: CustomPaint(
                          painter: _RouteLinePainter(progress: _loopController.value),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'RideTrack',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Realtime city movement',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 26),
                  _LoadingDots(controller: _loopController),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassLogo extends StatelessWidget {
  final Animation<double> pulse;

  const _GlassLogo({required this.pulse});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulse,
      builder: (context, _) {
        final glow = 0.15 + (pulse.value * 0.15);
        return Container(
          height: 108,
          width: 108,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(glow),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Center(
            child: Icon(Icons.directions_bike_rounded, color: Colors.white, size: 54),
          ),
        );
      },
    );
  }
}

class _SoftGlow extends StatelessWidget {
  final double size;
  final double opacity;

  const _SoftGlow({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Colors.white.withOpacity(opacity),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

class _RouteLinePainter extends CustomPainter {
  final double progress;

  _RouteLinePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    final path = Path()
      ..moveTo(0, size.height * 0.7)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.15,
        size.width * 0.5,
        size.height * 0.5,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height * 0.85,
        size.width,
        size.height * 0.35,
      );

    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;

    final metric = metrics.first;
    final dashLength = metric.length * 0.3;
    final start = metric.length * progress;
    final end = (start + dashLength).clamp(0, metric.length);
    final dashPath = metric.extractPath(start, end.toDouble());
    canvas.drawPath(dashPath, paint);

    final dotOffset = metric.getTangentForOffset(end.toDouble())?.position;
    if (dotOffset != null) {
      final dotPaint = Paint()..color = Colors.white;
      canvas.drawCircle(dotOffset, 4.2, dotPaint);
      canvas.drawCircle(dotOffset, 10, dotPaint..color = Colors.white.withOpacity(0.15));
    }
  }

  @override
  bool shouldRepaint(covariant _RouteLinePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _LoadingDots extends StatelessWidget {
  final AnimationController controller;

  const _LoadingDots({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final phase = (controller.value + (index * 0.2)) % 1.0;
            final scale = 0.6 + (0.6 * (1 - (phase - 0.5).abs() * 2).clamp(0, 1));
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              child: Transform.scale(
                scale: scale,
                child: const CircleAvatar(
                  radius: 4,
                  backgroundColor: Colors.white,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
