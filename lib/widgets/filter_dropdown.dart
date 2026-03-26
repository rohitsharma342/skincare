import 'package:flutter/material.dart';
import '../config/theme.dart';

class FilterDropdown extends StatelessWidget {
  final String hint;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const FilterDropdown({
    super.key,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: value != null && value!.isNotEmpty
            ? AppTheme.primaryColor.withOpacity(0.1)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value != null && value!.isNotEmpty
              ? AppTheme.primaryColor
              : AppTheme.dividerColor,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value != null && value!.isNotEmpty ? value : null,
          hint: Text(
            hint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: value != null && value!.isNotEmpty
                ? AppTheme.primaryColor
                : AppTheme.textSecondary,
          ),
          isDense: true,
          items: [
            DropdownMenuItem<String>(
              value: '',
              child: Text(
                'All',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            ...items.map((item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              );
            }),
          ],
          onChanged: (newValue) {
            onChanged(newValue == '' ? null : newValue);
          },
        ),
      ),
    );
  }
}