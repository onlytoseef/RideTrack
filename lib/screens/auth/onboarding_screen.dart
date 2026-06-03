import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:ridetrack/core/app_routes.dart';
import 'package:ridetrack/utils/app_colors.dart';
import 'package:ridetrack/utils/app_spacing.dart';
import 'package:ridetrack/widgets/animated_reveal.dart';
import 'package:ridetrack/widgets/primary_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _controller = PageController();
  int _pageIndex = 0;
  late final AnimationController _lineController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  final List<_OnboardData> _pages = const [
    _OnboardData(
      title: 'Live tracking that feels instant',
      subtitle: 'Real-time updates, floating markers, and precision ETAs across the city.',
      chip: 'Realtime tracking',
      icon: Icons.location_on_outlined,
      accent: AppColors.brandSecondary,
    ),
    _OnboardData(
      title: 'Smarter routing, less waiting',
      subtitle: 'Smart transport guidance with elegant route cards and live capacity.',
      chip: 'Smart routing',
      icon: Icons.route_outlined,
      accent: AppColors.brandPrimary,
    ),
    _OnboardData(
      title: 'Arrive with confidence',
      subtitle: 'Sleek alerts, reliable timing, and premium urban transit experience.',
      chip: 'City-ready',
      icon: Icons.notifications_active_outlined,
      accent: AppColors.brandAccent,
    ),
  ];

  @override
  void dispose() {
    _lineController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Expanded(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    return PageView.builder(
                      controller: _controller,
                      onPageChanged: (index) {
                        setState(() => _pageIndex = index);
                      },
                      itemCount: _pages.length,
                      itemBuilder: (context, index) {
                        final page = _pages[index];
                        final pageOffset = (_controller.hasClients
                                ? _controller.page ?? _pageIndex.toDouble()
                                : _pageIndex.toDouble()) -
                            index;
                        final translate = 18 * pageOffset;
                        final opacity = (1 - pageOffset.abs() * 0.3).clamp(0.0, 1.0);

                        return AnimatedReveal(
                          delay: Duration(milliseconds: 80 * (index + 1)),
                          child: Opacity(
                            opacity: opacity,
                            child: Transform.translate(
                              offset: Offset(translate, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 12),
                                  _OnboardingIllustration(
                                    data: page,
                                    lineController: _lineController,
                                  ),
                                  const SizedBox(height: 28),
                                  _GlassPanel(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _TagChip(label: page.chip, color: page.accent),
                                        const SizedBox(height: 16),
                                        Text(
                                          page.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium
                                              ?.copyWith(color: AppColors.brandPrimary),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          page.subtitle,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(color: AppColors.textDark),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(
                  _pages.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(right: 8),
                    height: 6,
                    width: _pageIndex == index ? 32 : 12,
                    decoration: BoxDecoration(
                      color: _pageIndex == index
                          ? AppColors.brandPrimary
                          : AppColors.brandPrimary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: _pageIndex == _pages.length - 1 ? 'Continue' : 'Next',
                onPressed: () {
                  if (_pageIndex == _pages.length - 1) {
                    Navigator.pushReplacementNamed(context, AppRoutes.login);
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 360),
                      curve: Curves.easeOutCubic,
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, AppRoutes.login);
                },
                child: const Text('Skip for now'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardData {
  final String title;
  final String subtitle;
  final String chip;
  final IconData icon;
  final Color accent;

  const _OnboardData({
    required this.title,
    required this.subtitle,
    required this.chip,
    required this.icon,
    required this.accent,
  });
}

class _OnboardingIllustration extends StatelessWidget {
  final _OnboardData data;
  final AnimationController lineController;

  const _OnboardingIllustration({
    required this.data,
    required this.lineController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          colors: [
            AppColors.brandSecondary.withOpacity(0.85),
            AppColors.brandPrimary.withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPrimary.withOpacity(0.25),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.12,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.1),
                      Colors.transparent,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.16),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.25)),
              ),
              child: Icon(data.icon, color: Colors.white, size: 30),
            ),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: AnimatedBuilder(
              animation: lineController,
              builder: (context, _) {
                return CustomPaint(
                  size: const Size(220, 120),
                  painter: _RoutePainter(progress: lineController.value),
                );
              },
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: _GlassBusCard(accent: data.accent),
          ),
        ],
      ),
    );
  }
}

class _GlassBusCard extends StatelessWidget {
  final Color accent;

  const _GlassBusCard({required this.accent});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: 140,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.16),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    height: 10,
                    width: 10,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Bus 21A',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Arrives in',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 4),
              const Text(
                '3 min',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  final double progress;

  _RoutePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path()
      ..moveTo(0, size.height * 0.8)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.1,
        size.width * 0.6,
        size.height * 0.6,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.9,
        size.width,
        size.height * 0.3,
      );

    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final head = metric.length * progress;
    final tail = (head - metric.length * 0.25).clamp(0, metric.length);
    final dash = metric.extractPath(tail.toDouble(), head);
    canvas.drawPath(dash, paint);

    final dotPosition = metric.getTangentForOffset(head)?.position;
    if (dotPosition != null) {
      final dotPaint = Paint()..color = Colors.white;
      canvas.drawCircle(dotPosition, 4.5, dotPaint);
      canvas.drawCircle(dotPosition, 10, dotPaint..color = Colors.white.withOpacity(0.18));
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _GlassPanel extends StatelessWidget {
  final Widget child;

  const _GlassPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.6),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.6)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final Color color;

  const _TagChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: AppColors.brandPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
