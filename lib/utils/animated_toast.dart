import 'package:flutter/material.dart';

class AnimatedToast {
  static void show(
    BuildContext context, {
    required String message,
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    final colorScheme = Theme.of(context).colorScheme;
    final background = isError ? colorScheme.error : colorScheme.primary;
    final foreground = colorScheme.onPrimary;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) {
        return _AnimatedToastEntry(
          message: message,
          background: background,
          foreground: foreground,
          onDismissed: () => entry.remove(),
          duration: duration,
          isError: isError,
        );
      },
    );

    overlay.insert(entry);
  }
}

class _AnimatedToastEntry extends StatefulWidget {
  const _AnimatedToastEntry({
    required this.message,
    required this.background,
    required this.foreground,
    required this.onDismissed,
    required this.duration,
    required this.isError,
  });

  final String message;
  final Color background;
  final Color foreground;
  final VoidCallback onDismissed;
  final Duration duration;
  final bool isError;

  @override
  State<_AnimatedToastEntry> createState() => _AnimatedToastEntryState();
}

class _AnimatedToastEntryState extends State<_AnimatedToastEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _offset = Tween<Offset>(
      begin: const Offset(0, -0.2),
      end: Offset.zero,
    ).animate(_opacity);

    _controller.forward();
    _dismissAfterDelay();
  }

  Future<void> _dismissAfterDelay() async {
    await Future.delayed(widget.duration);
    if (!mounted) return;
    await _controller.reverse();
    if (!mounted) return;
    widget.onDismissed();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      top: 16,
      child: SafeArea(
        child: FadeTransition(
          opacity: _opacity,
          child: SlideTransition(
            position: _offset,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: widget.background,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 16,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.isError ? Icons.error_outline : Icons.check_circle_outline,
                      color: widget.foreground,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.message,
                        style: TextStyle(
                          color: widget.foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
