import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class StatusFilterChips<T> extends StatelessWidget {
  const StatusFilterChips({
    super.key,
    required this.options,
    required this.selectedStatus,
    required this.onSelected,
  });

  final List<(T, String)> options;
  final T selectedStatus;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            for (final option in options) ...[
              ChoiceChip(
                label: Text(option.$2),
                selected: selectedStatus == option.$1,
                selectedColor: AppColors.primaryColor.withValues(alpha: 0.18),
                side: BorderSide(
                  color: selectedStatus == option.$1
                      ? AppColors.primaryColor
                      : Colors.grey.shade300,
                ),
                labelStyle: TextStyle(
                  color: selectedStatus == option.$1
                      ? AppColors.secondryColor
                      : Colors.grey.shade700,
                  fontWeight: FontWeight.bold,
                ),
                onSelected: (_) => onSelected(option.$1),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }
}
