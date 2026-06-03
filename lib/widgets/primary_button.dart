import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isExpanded;
  final bool isLoading;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isExpanded = true,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = ElevatedButton.styleFrom(
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.symmetric(vertical: 14),
    );

    final Color spinnerColor = Theme.of(context).colorScheme.onPrimary;
    final VoidCallback? effectiveOnPressed = isLoading ? null : onPressed;

    final Widget content = isLoading
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(spinnerColor),
                ),
              ),
              const SizedBox(width: 12),
              Text(label),
            ],
          )
        : Text(label);

    final button = icon == null || isLoading
        ? ElevatedButton(onPressed: effectiveOnPressed, style: style, child: content)
        : ElevatedButton.icon(
            onPressed: effectiveOnPressed,
            style: style,
            icon: Icon(icon, size: 18),
            label: Text(label),
          );

    return isExpanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
