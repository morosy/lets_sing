import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.icon,
    this.isFilled = true,
    this.height = 72,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData icon;
  final bool isFilled;
  final double height;

  @override
  Widget build(BuildContext context) {
    final Color background = isFilled
        ? AppColors.primary
        : AppColors.primaryLight;
    final Color foreground = isFilled ? Colors.white : AppColors.icon;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 30),
        label: Text(label),
      ),
    );
  }
}
