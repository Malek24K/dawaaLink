import 'package:flutter/material.dart';
import '../../models.dart';
import '../formatters.dart';
import 'dawaa_card.dart';
import 'status_chip.dart';
class ReservationCard extends StatelessWidget {
  final Reservation order;
  final bool showCustomer;
  final List<Widget> actions;
  const ReservationCard({super.key, required this.order, this.showCustomer = false, this.actions = const []});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return DawaaCard(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(alignment: WrapAlignment.spaceBetween, runSpacing: 8, spacing: 8, crossAxisAlignment: WrapCrossAlignment.center,
        children: [StatusChip(status: order.status), Text('#${order.id.length > 8 ? order.id.substring(0, 8) : order.id}',
          textDirection: TextDirection.ltr, style: theme.textTheme.bodySmall)]),
      const SizedBox(height: 18),
      Text(order.medicineName, style: theme.textTheme.titleLarge),
      const SizedBox(height: 5),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 3), child: Icon(
          showCustomer ? Icons.person_outline_rounded : Icons.local_pharmacy_outlined, size: 19, color: cs.primary)),
        const SizedBox(width: 7), Expanded(child: Text(showCustomer ? 'العميل: ${order.userName ?? 'غير محدد'}' : order.pharmacyName)),
      ]),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
        color: cs.surface, borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(spacing: 16, runSpacing: 8, children: [
            Text(order.quantityRecorded ? 'الكمية: ${order.quantity} عبوة' : 'الكمية غير موثّقة في هذا الحجز القديم'),
            Text(order.price == null ? 'الإجمالي غير موثّق' : 'الإجمالي: ${formatPrice(order.price!)}',
              style: theme.textTheme.titleSmall?.copyWith(color: cs.primary)),
          ]),
          if (order.unitPrice != null) Padding(padding: const EdgeInsets.only(top: 7),
            child: Text('سعر العبوة عند الحجز: ${formatPrice(order.unitPrice!)}', style: theme.textTheme.bodySmall)),
        ])),
      const SizedBox(height: 12),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 2), child: Icon(Icons.schedule_rounded, size: 16, color: cs.onSurfaceVariant)),
        const SizedBox(width: 6), Expanded(child: Text(order.createdAt == null ? 'تاريخ الحجز غير موثّق' : formatDateTime(order.createdAt!),
          style: theme.textTheme.bodySmall)),
      ]),
      if (order.requiresPrescription) ...[const SizedBox(height: 10), const Text('يلزم التحقق من الوصفة عند الاستلام.')],
      if (order.isDelivery) ...[const SizedBox(height: 10), const Text('طلب توصيل سابق — يُتابع بالتنسيق مع الصيدلية.')],
      if (actions.isNotEmpty) ...[
        const SizedBox(height: 16), Divider(height: 1, color: cs.outlineVariant), const SizedBox(height: 16),
        Wrap(spacing: 10, runSpacing: 10, children: actions),
      ],
    ]));
  }
}
