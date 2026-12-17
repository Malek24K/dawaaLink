import 'package:flutter/material.dart';
import '../../firebase_service.dart';
import '../../models.dart';
import '../../core/widgets/async_data.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/catalog_cards.dart';
import '../../core/widgets/category_chip.dart';
import '../../core/widgets/dawaa_card.dart';
import '../../core/widgets/section_header.dart';
import '../medicine/medicine_detail_screen.dart';
import '../orders/orders_screen.dart';
import '../pharmacy/pharmacy_detail_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';

class YouthHomeScreen extends StatelessWidget {
  final VoidCallback? onSettingsTap, onSearchTap, onOrdersTap;
  const YouthHomeScreen({super.key, this.onSettingsTap, this.onSearchTap, this.onOrdersTap});
  void _openSearch(BuildContext context, {MedicineCategory? category, SearchScope scope = SearchScope.medicines}) {
    if (category == null && scope == SearchScope.medicines && onSearchTap != null) { onSearchTap!(); return; }
    Navigator.push(context, MaterialPageRoute(builder: (_) => YouthSearchScreen(initialCategory: category, initialScope: scope)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(
    title: const Text('دواء لينك'), leadingWidth: 76,
    leading: const Align(alignment: AlignmentDirectional.centerStart,
      child: Padding(padding: EdgeInsetsDirectional.only(start: 20), child: BrandMark(size: 44))),
    actions: [Padding(padding: const EdgeInsetsDirectional.only(end: 12), child: IconButton(
      tooltip: 'الإعدادات', icon: const Icon(Icons.settings_outlined),
      onPressed: onSettingsTap ?? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))))],
    ), body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1100),
      child: AsyncData<List<Medicine>>(streamFactory: FirebaseService.getMedicines, builder: (context, medicines) =>
        AsyncData<List<Pharmacy>>(streamFactory: FirebaseService.getPharmacies, builder: (context, pharmacies) {
          final displayed = medicines.take(6).toList();
          final places = List<Pharmacy>.from(pharmacies)..sort((a, b) {
            if (a.isOpen != b.isOpen) return a.isOpen ? -1 : 1;
            return a.name.compareTo(b.name);
          });
          return ListView(key: const PageStorageKey('home'), padding: const EdgeInsets.all(20), children: [
            DawaaHero(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const ExcludeSemantics(child: Icon(Icons.medication_outlined, size: 32)),
              const SizedBox(height: 18),
              Text('دواؤك، بخطوات أوضح', style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: Colors.white)),
              const SizedBox(height: 8),
              const Text('ابحث عن الدواء، اختر الصيدلية، ثم أكّد الكمية والاستلام.',
                style: TextStyle(color: Color(0xFFE2F1ED), height: 1.8)),
              const SizedBox(height: 24), Semantics(button: true, label: 'ابحث عن دواء',
                child: Material(color: Colors.white, borderRadius: BorderRadius.circular(999),
                  child: InkWell(borderRadius: BorderRadius.circular(999), onTap: () => _openSearch(context),
                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      child: Row(children: [
                        const ExcludeSemantics(child: Icon(Icons.search, color: Color(0xFF14685F))),
                        const SizedBox(width: 12),
                        const Expanded(child: ExcludeSemantics(child: Text('ابحث عن دواء',
                          style: TextStyle(color: Color(0xFF526875), fontSize: 16)))),
                        ExcludeSemantics(child: Container(width: 34, height: 34, alignment: Alignment.center,
                          decoration: const BoxDecoration(color: Color(0xFF14685F), shape: BoxShape.circle),
                          child: const Icon(Icons.arrow_back_rounded, size: 18, color: Colors.white))),
                      ]))))),
            ])),
            const SizedBox(height: 16),
            LayoutBuilder(builder: (context, constraints) {
              final paired = constraints.maxWidth >= 340 && MediaQuery.textScalerOf(context).scale(16) <= 24;
              final width = paired ? (constraints.maxWidth - 12) / 2 : constraints.maxWidth;
              return Wrap(spacing: 12, runSpacing: 12, children: [
                SizedBox(width: width, child: DawaaCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  onTap: () => _openSearch(context, scope: SearchScope.pharmacies),
                  child: Row(children: [
                    const DawaaIconTile(icon: Icons.local_pharmacy_outlined, size: 44), const SizedBox(width: 12),
                    Expanded(child: Text('تصفح الصيدليات', style: Theme.of(context).textTheme.titleSmall)),
                  ]))),
                SizedBox(width: width, child: DawaaCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  onTap: onOrdersTap ?? () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const OrdersScreen())),
                  child: Row(children: [
                    const DawaaIconTile(icon: Icons.receipt_long_outlined, size: 44), const SizedBox(width: 12),
                    Expanded(child: Text('حجوزاتي', style: Theme.of(context).textTheme.titleSmall)),
                  ]))),
              ]);
            }),
            const SizedBox(height: 30), const SectionHeader(title: 'تصفح حسب الفئة'),
            const SizedBox(height: 12), CategoryChipsRow(padding: const EdgeInsets.symmetric(vertical: 4), onSelect: (category) => _openSearch(context, category: category)),
            const SizedBox(height: 26), SectionHeader(title: 'دليل الأدوية', actionLabel: 'عرض الكل', onAction: () => _openSearch(context)),
            const SizedBox(height: 12),
            if (displayed.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('لم تُضف أدوية إلى الدليل بعد.')),
            DawaaResponsiveCards(children: [
              for (final medicine in displayed) Padding(padding: const EdgeInsets.only(bottom: 14),
                child: MedicineListCard(medicine: medicine,
                  pharmacyCount: pharmacies.where((p) => p.has(medicine.id)).length,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MedicineDetailScreen(medicine: medicine))))),
            ]),
            const SizedBox(height: 16), SectionHeader(title: 'الصيدليات', actionLabel: 'عرض الكل',
              onAction: () => _openSearch(context, scope: SearchScope.pharmacies)),
            const SizedBox(height: 12),
            if (places.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('لا توجد صيدليات مسجلة حالياً.')),
            DawaaResponsiveCards(children: [
              for (final pharmacy in places.take(3)) Padding(padding: const EdgeInsets.only(bottom: 14),
                child: PharmacyListCard(pharmacy: pharmacy, onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => PharmacyDetailScreen(pharmacy: pharmacy))))),
            ]),
            const SizedBox(height: 16), Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(20)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(padding: const EdgeInsets.only(top: 1), child: Icon(Icons.info_outline, size: 18,
                  color: Theme.of(context).colorScheme.onSecondaryContainer)),
                const SizedBox(width: 10),
                Expanded(child: Text('التوفر يتغير حتى تأكيد الحجز. الأسعار المعروضة مصدرها دليل المنصة.',
                  style: Theme.of(context).textTheme.bodySmall)),
              ])),
            const SizedBox(height: 16),
          ]);
        })),
    ))));
}
