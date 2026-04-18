import 'package:flutter/material.dart';

/// Custom button widget
class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isEnabled;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;
  final double? width;

  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disabledColor = isDark
        ? const Color(0xFF374151)
        : const Color(0xFFCBD5E1);

    final effectiveBackground =
        backgroundColor ??
        (isEnabled ? const Color(0xFF0EA5A4) : disabledColor);

    return SizedBox(
      width: width,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: isEnabled
              ? LinearGradient(
                  colors: [
                    effectiveBackground.withValues(alpha: 0.92),
                    effectiveBackground.withValues(alpha: 0.72),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          boxShadow: isEnabled
              ? [
                  BoxShadow(
                    color: effectiveBackground.withValues(alpha: 0.24),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: ElevatedButton.icon(
          onPressed: isLoading || !isEnabled ? null : onPressed,
          icon: isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Icon(icon ?? Icons.check),
          label: Text(isLoading ? 'Processing...' : label),
          style: ElevatedButton.styleFrom(
            backgroundColor: isEnabled ? Colors.transparent : disabledColor,
            foregroundColor:
                textColor ?? (isDark ? Colors.white : const Color(0xFF0F172A)),
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            disabledBackgroundColor: disabledColor,
          ),
        ),
      ),
    );
  }
}
