import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppSortDropdown<T> extends StatelessWidget {
  const AppSortDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.width = 124,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          dropdownColor: AppColors.primaryDark,
          iconEnabledColor: Colors.white,
          borderRadius: BorderRadius.circular(18),
          isExpanded: true,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
