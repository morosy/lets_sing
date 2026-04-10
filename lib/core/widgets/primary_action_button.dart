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
    this.axis = Axis.horizontal,
    this.iconSize = 30,
    this.spacing = 10,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData icon;
  final bool isFilled;
  final double height;
  final Axis axis;
  final double iconSize;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final Color background = isFilled
        ? AppColors.primary
        : AppColors.primaryLight;
    final Color foreground = isFilled ? Colors.white : AppColors.icon;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        onPressed: onPressed,
        child: axis == Axis.vertical
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(icon, size: iconSize),
                  SizedBox(height: spacing),
                  Text(label),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(icon, size: iconSize),
                  SizedBox(width: spacing),
                  Text(label),
                ],
              ),
      ),
    );
  }
}
