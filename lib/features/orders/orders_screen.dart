import 'package:flutter/material.dart';
import '../../firebase_service.dart';
import '../../models.dart';
import '../../core/helpers.dart';
import '../../core/widgets/async_data.dart';
import '../../core/widgets/filter_results_layout.dart';
import '../../core/widgets/async_action_button.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/reservation_card.dart';
import '../review/add_review_screen.dart';
import '../pharmacy/pharmacy_detail_screen.dart';
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}
class _OrdersScreenState extends State<OrdersScreen> {
  String _filter = 'active';
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('حجوزاتي')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900),
      child: AsyncData<List<Reservation>>(sourceKey: FirebaseService.userId,
        streamFactory: FirebaseService.getUserReservations, builder: (context, orders) {
          final rows = orders.where((order) => switch (_filter) {
            'active' => order.status.isActive,
            'delivered' => order.status == ReservationStatus.delivered,
            'closed' => order.status == ReservationStatus.cancelled || order.status == ReservationStatus.rejected,
            _ => true,
          }).toList();
          return FilterResultsLayout(filters: [
            Padding(padding: const EdgeInsets.all(20), child: Align(alignment: AlignmentDirectional.centerStart,
              child: Wrap(spacing: 8, runSpacing: 8, children: [
                for (final entry in const {'active': 'نشطة', 'delivered': 'مستلمة', 'closed': 'ملغاة / اعتذار', 'all': 'الكل'}.entries)
                  ChoiceChip(label: Text(entry.value), selected: _filter == entry.key,
                    onSelected: (_) => setState(() => _filter = entry.key)),
              ]))),
            ], results: rows.isEmpty ? const EmptyState(title: 'لا توجد حجوزات في هذا القسم',
              message: 'ابحث عن دواء واحجزه من صيدلية متاحة، أو اختر قسم الكل لمراجعة السجل.')
              : ListView.separated(padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                itemCount: rows.length, separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final order = rows[index];
                  return ReservationCard(key: ValueKey(order.id), order: order, actions: [
                    if (order.pharmacyId != null) AsyncActionButton(label: 'بيانات الصيدلية', outlined: true,
                      onPressed: () async {
                        final pharmacy = await FirebaseService.getPharmacistPharmacy(order.pharmacyId!).first;
                        if (!context.mounted) return;
                        if (pharmacy == null) { showError(context, 'لم يعد ملف الصيدلية متاحاً.'); return; }
                        await Navigator.push(context, MaterialPageRoute(builder: (_) => PharmacyDetailScreen(pharmacy: pharmacy)));
                      }),
                    if (order.status.canCancel) AsyncActionButton(label: 'إلغاء الحجز', outlined: true,
                      onPressed: () async {
                        final confirmed = await confirmAction(context, title: 'إلغاء الحجز؟',
                          message: 'سيبقى الحجز في السجل، وتُعاد الكمية إذا كان النظام قد خصمها.', confirmLabel: 'إلغاء الحجز');
                        if (confirmed) await FirebaseService.cancelReservation(order.id);
                      }),
                    if (order.status == ReservationStatus.delivered && order.pharmacyId != null)
                      OutlinedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
                        AddReviewScreen(pharmacyId: order.pharmacyId!, pharmacyName: order.pharmacyName))),
                        icon: const Icon(Icons.star_outline), label: const Text('تقييم الصيدلية')),
                  ]);
                }),
          );
        }),
    )));
}
