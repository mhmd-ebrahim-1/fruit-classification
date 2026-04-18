import 'package:flutter/material.dart';

/// Custom slider widget with label
class LabeledSlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final String Function(double)? formatter;

  const LabeledSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark
        ? const Color(0xFFE2E8F0)
        : const Color(0xFF0F172A);
    final valueChipColor = isDark
        ? const Color(0x332DD4BF)
        : const Color(0x220D9488);
    final valueBorderColor = isDark
        ? const Color(0x66475569)
        : const Color(0x66A5B4FC);
    final valueTextColor = isDark
        ? const Color(0xFF7DD3FC)
        : const Color(0xFF0369A1);
    final inactiveTrack = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFC7D2FE);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: labelColor,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: valueChipColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: valueBorderColor),
              ),
              child: Text(
                formatter?.call(value) ?? value.toStringAsFixed(2),
                style: TextStyle(
                  color: valueTextColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: const Color(0xFF2DD4BF),
            inactiveTrackColor: inactiveTrack,
            thumbColor: const Color(0xFF67E8F9),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            trackHeight: 4,
            overlayColor: const Color(0x332DD4BF),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          ),
          child: Slider(value: value, min: min, max: max, onChanged: onChanged),
        ),
      ],
    );
  }
}
