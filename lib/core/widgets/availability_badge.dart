import 'package:flutter/material.dart';
class AvailabilityBadge extends StatelessWidget {
  final int pharmacyCount;
  final bool inStock;
  const AvailabilityBadge({super.key, required this.pharmacyCount, this.inStock = true});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final available = inStock && pharmacyCount > 0;
    final tone = available ? cs.primary : cs.onSurfaceVariant;
    return Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: available ? cs.primaryContainer : cs.surfaceContainer,
        borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: tone, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(available ? 'متوفر لدى $pharmacyCount صيدلية' : 'غير متوفر حالياً',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tone)),
      ]));
  }
}
