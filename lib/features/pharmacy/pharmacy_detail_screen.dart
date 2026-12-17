import 'package:flutter/material.dart';
import '../../firebase_service.dart';
import '../../models.dart';
import '../../core/formatters.dart';
import '../../core/helpers.dart';
import '../../core/widgets/app_notice.dart';
import '../../core/widgets/async_data.dart';
import '../../core/widgets/catalog_cards.dart';
import '../../core/widgets/dawaa_card.dart';
import '../../core/widgets/empty_state.dart';
import '../medicine/medicine_detail_screen.dart';
import '../review/add_review_screen.dart';

class PharmacyDetailScreen extends StatelessWidget {
  final Pharmacy pharmacy;
  const PharmacyDetailScreen({super.key, required this.pharmacy});
  @override
  Widget build(BuildContext context) => DefaultTabController(length: 3,
    child: Scaffold(appBar: AppBar(title: Text(pharmacy.name, maxLines: 2, overflow: TextOverflow.ellipsis),
      bottom: TabBar(tabs: [Tab(height: 50 + MediaQuery.textScalerOf(context).scale(15) * 1.4, icon: const Icon(Icons.medication_outlined), text: 'الأدوية'),
        Tab(height: 50 + MediaQuery.textScalerOf(context).scale(15) * 1.4, icon: const Icon(Icons.info_outline), text: 'المعلومات'),
        Tab(height: 50 + MediaQuery.textScalerOf(context).scale(15) * 1.4, icon: const Icon(Icons.star_outline), text: 'التقييمات')])),
      body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900),
        child: AsyncData<Pharmacy?>(sourceKey: pharmacy.id,
          streamFactory: () => FirebaseService.getPharmacistPharmacy(pharmacy.id), builder: (context, current) {
            if (current == null) return const EmptyState(title: 'الصيدلية غير موجودة');
            return TabBarView(children: [
              AsyncData<List<Medicine>>(streamFactory: FirebaseService.getMedicines, builder: (context, medicines) {
                final rows = medicines.where((m) => current.has(m.id)).toList()..sort((a, b) => a.name.compareTo(b.name));
                if (rows.isEmpty) return const EmptyState(title: 'لا توجد أدوية متاحة حالياً',
                  message: 'قد يحتاج مخزون الصيدلية إلى التحديث.');
                return ListView.separated(padding: const EdgeInsets.all(20), itemCount: rows.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 12), itemBuilder: (context, index) {
                    if (index == 0) return AppNotice(current.isOpen ? 'اختر الدواء لمراجعة السعر والكمية وتأكيد الاستلام.'
                      : 'الصيدلية مغلقة حالياً. يمكنك التصفح، لكن الحجز غير متاح.');
                    final medicine = rows[index - 1];
                    return MedicineListCard(medicine: medicine, quantity: current.qty(medicine.id),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
                        MedicineDetailScreen(medicine: medicine, initialPharmacyId: current.id))));
                  });
              }),
              ListView(padding: const EdgeInsets.all(20), children: [
                DawaaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const DawaaIconTile(icon: Icons.local_pharmacy_outlined, size: 64),
                  const SizedBox(height: 18),
                  Text(current.name, style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 14),
                  Text(current.area.isEmpty ? 'العنوان غير محدد' : current.area,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)), const SizedBox(height: 8),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: current.isOpen ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(10)),
                    child: Text(current.isOpen ? 'مفتوحة لاستقبال الحجوزات' : 'مغلقة حالياً',
                      style: Theme.of(context).textTheme.labelMedium)), const SizedBox(height: 8),
                  Text(current.hasDelivery ? 'توفر توصيلاً بالتنسيق هاتفياً' : 'الاستلام من الصيدلية'),
                  const SizedBox(height: 16), SelectableText(current.phone.isEmpty ? 'الهاتف غير محدد' : current.phone,
                    textDirection: current.phone.isEmpty ? null : TextDirection.ltr,
                    style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12), OutlinedButton.icon(onPressed: current.phone.isEmpty ? null : () => callPhone(context, current.phone),
                    icon: const Icon(Icons.phone_outlined), label: const Text('اتصال بالصيدلية')),
                ])), const SizedBox(height: 16),
                const AppNotice('لا نعرض مسافة تقديرية أو ترتيب «الأقرب» قبل توفر موقع موثّق وحساب فعلي للمسافة.'),
              ]),
              _Reviews(pharmacy: current),
            ]);
          }),
      ))));
}
class _Reviews extends StatelessWidget {
  final Pharmacy pharmacy;
  const _Reviews({required this.pharmacy});
  @override
  Widget build(BuildContext context) => AsyncData<List<PharmacyReview>>(sourceKey: pharmacy.id,
    streamFactory: () => FirebaseService.getReviews(pharmacy.id), builder: (context, reviews) {
      final average = reviews.isEmpty ? null : reviews.fold<int>(0, (sum, review) => sum + review.rating) / reviews.length;
      return ListView.separated(padding: const EdgeInsets.all(20), itemCount: reviews.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 12), itemBuilder: (context, index) {
          if (index == 0) return DawaaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const DawaaIconTile(icon: Icons.star_outline, size: 56),
            const SizedBox(height: 16),
            Text(average == null ? 'لا توجد تقييمات بعد' : '${average.toStringAsFixed(1)} من 5 • ${reviews.length} تقييم',
              style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8), const Text('يمكن التقييم بعد استلام طلب من هذه الصيدلية.'),
            const SizedBox(height: 16), OutlinedButton.icon(onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => AddReviewScreen(pharmacyId: pharmacy.id, pharmacyName: pharmacy.name))),
              icon: const Icon(Icons.star_outline), label: const Text('إضافة / تحديث تقييمي')),
          ]));
          final review = reviews[index - 1];
          return DawaaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const DawaaIconTile(icon: Icons.person_outline, size: 40),
              const SizedBox(width: 12),
              Expanded(child: Text(review.userName, style: Theme.of(context).textTheme.titleMedium)),
            ]),
            const SizedBox(height: 12),
            Text('${review.rating} من 5 نجوم', style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: Theme.of(context).colorScheme.primary)),
            if (review.comment.isNotEmpty) ...[const SizedBox(height: 8), Text(review.comment)],
            if (review.createdAt != null) ...[const SizedBox(height: 8), Text(formatDateTime(review.createdAt!),
              style: Theme.of(context).textTheme.bodySmall)],
          ]));
        });
    });
}
