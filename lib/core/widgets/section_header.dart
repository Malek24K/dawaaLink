import 'package:flutter/material.dart';
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? icon;
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction, this.icon});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      if (icon != null) ...[
        Container(width: 34, height: 34, alignment: Alignment.center,
          decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, size: 19, color: cs.primary)),
        const SizedBox(width: 10),
      ] else ...[
        Container(width: 6, height: 6, decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle)),
        const SizedBox(width: 10),
      ],
      Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
      if (onAction != null && actionLabel != null)
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(48, 40),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            shape: const StadiumBorder(), backgroundColor: cs.primaryContainer.withAlpha(120)),
          onPressed: onAction, child: Text(actionLabel!)),
    ]);
  }
}
