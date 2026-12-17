import 'package:flutter/material.dart';
import '../../models.dart';
class CategoryChip extends StatelessWidget {
  final MedicineCategory category;
  final bool isSelected;
  final VoidCallback? onTap;
  const CategoryChip({super.key, required this.category, this.isSelected = false, this.onTap});
  @override
  Widget build(BuildContext context) => FilterChip(selected: isSelected, showCheckmark: false,
    avatar: Icon(category.icon, size: 19, color: Theme.of(context).colorScheme.primary), label: Text(category.label),
    onSelected: onTap == null ? null : (_) => onTap!());
}
class CategoryChipsRow extends StatelessWidget {
  final MedicineCategory? selected;
  final ValueChanged<MedicineCategory?> onSelect;
  final EdgeInsetsGeometry padding;
  const CategoryChipsRow({super.key, this.selected, required this.onSelect,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 4)});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none, padding: padding, child: Row(children: [
      FilterChip(label: const Text('الكل'), showCheckmark: false, selected: selected == null, onSelected: (_) => onSelect(null)),
      for (final category in MedicineCategory.values) ...[
        const SizedBox(width: 8), CategoryChip(category: category, isSelected: selected == category,
          onTap: () => onSelect(selected == category ? null : category)),
      ],
    ]));
}
