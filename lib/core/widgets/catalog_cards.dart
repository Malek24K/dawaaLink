import 'package:flutter/material.dart';
import '../../models.dart';
import 'dawaa_card.dart';
import 'medicine_icon.dart';
import 'price_tag.dart';

class MedicineListCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onTap;
  final int? pharmacyCount;
  final int? quantity;
  const MedicineListCard({super.key, required this.medicine, required this.onTap, this.pharmacyCount, this.quantity});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return DawaaCard(onTap: onTap, padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        MedicineIcon(medicine: medicine), const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(medicine.name, style: theme.textTheme.titleMedium),
          if (medicine.dose.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 3),
            child: Text(medicine.dose, style: theme.textTheme.bodySmall)),
        ])),
        const SizedBox(width: 8),
        Container(width: 34, height: 34, alignment: Alignment.center,
          decoration: BoxDecoration(color: cs.surfaceContainer, shape: BoxShape.circle),
          child: Icon(Icons.chevron_left_rounded, size: 22, color: cs.onSurfaceVariant)),
      ]),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (medicine.hasValidPrice) PriceTag(price: medicine.price, oldPrice: medicine.oldPrice)
          else Text('السعر غير متاح', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _CatalogTag(
              label: quantity != null ? 'المخزون: $quantity' : pharmacyCount == null
                ? 'عرض التوفر' : pharmacyCount! > 0 ? 'متوفر لدى $pharmacyCount صيدلية' : 'غير متوفر حالياً',
              icon: quantity != null ? Icons.inventory_2_outlined : Icons.local_pharmacy_outlined,
              highlighted: (pharmacyCount ?? 0) > 0 || (quantity ?? 0) > 0,
            ),
            if (medicine.requiresPrescription) const _CatalogTag(label: 'تحتاج وصفة', icon: Icons.description_outlined),
          ]),
        ]),
      ),
    ]));
  }
}

class PharmacyListCard extends StatelessWidget {
  final Pharmacy pharmacy;
  final VoidCallback onTap;
  const PharmacyListCard({super.key, required this.pharmacy, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return DawaaCard(onTap: onTap, padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        const DawaaIconTile(icon: Icons.local_pharmacy_outlined, size: 56),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(pharmacy.name, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Row(children: [
            Icon(Icons.location_on_outlined, size: 16, color: cs.onSurfaceVariant),
            const SizedBox(width: 4),
            Expanded(child: Text(pharmacy.area.isEmpty ? 'المنطقة غير محددة' : pharmacy.area,
              style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
          ]),
        ])),
        const SizedBox(width: 8),
        Container(width: 34, height: 34, alignment: Alignment.center,
          decoration: BoxDecoration(color: cs.surfaceContainer, shape: BoxShape.circle),
          child: Icon(Icons.chevron_left_rounded, size: 22, color: cs.onSurfaceVariant)),
      ]),
      const SizedBox(height: 14),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _CatalogTag(label: pharmacy.isOpen ? 'مفتوحة للحجز' : 'مغلقة حالياً',
          icon: pharmacy.isOpen ? Icons.check_circle_outline_rounded : Icons.schedule_rounded,
          highlighted: pharmacy.isOpen),
        if (pharmacy.hasDelivery) const _CatalogTag(label: 'توصيل بالتنسيق هاتفياً', icon: Icons.local_shipping_outlined),
      ]),
    ]));
  }
}

class _CatalogTag extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool highlighted;
  const _CatalogTag({required this.label, required this.icon, this.highlighted = false});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = highlighted ? cs.onPrimaryContainer : cs.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(color: highlighted ? cs.primaryContainer : cs.surfaceContainer,
        borderRadius: BorderRadius.circular(999)),
      child: Text.rich(TextSpan(children: [
        WidgetSpan(alignment: PlaceholderAlignment.middle,
          child: Padding(padding: const EdgeInsetsDirectional.only(end: 6),
            child: Icon(icon, size: 15, color: tone))),
        TextSpan(text: label),
      ]), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tone)),
    );
  }
}
