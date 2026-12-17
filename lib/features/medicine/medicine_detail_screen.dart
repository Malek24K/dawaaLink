import 'package:flutter/material.dart';
import '../../firebase_service.dart';
import '../../models.dart';
import '../../core/errors.dart';
import '../../core/formatters.dart';
import '../../core/helpers.dart';
import '../../core/validation.dart';
import '../../core/widgets/app_notice.dart';
import '../../core/widgets/async_data.dart';
import '../../core/widgets/dawaa_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/medicine_icon.dart';
import '../../core/widgets/price_tag.dart';
import '../../core/widgets/section_header.dart';

class MedicineDetailScreen extends StatefulWidget {
  final Medicine medicine;
  final String? initialPharmacyId;
  const MedicineDetailScreen({super.key, required this.medicine, this.initialPharmacyId});
  @override
  State<MedicineDetailScreen> createState() => _MedicineDetailScreenState();
}
class _MedicineDetailScreenState extends State<MedicineDetailScreen> {
  String? _selectedId, _requestId, _error;
  int _quantity = 1;
  bool _busy = false;
  @override
  void initState() { super.initState(); _selectedId = widget.initialPharmacyId; }
  void _select(Pharmacy pharmacy, Medicine medicine) => setState(() {
    _selectedId = pharmacy.id; _quantity = _quantity.clamp(1, pharmacy.qty(medicine.id)).toInt();
    _requestId = null; _error = null;
  });
  void _setQuantity(int value) => setState(() { _quantity = value; _requestId = null; _error = null; });
  Future<void> _reserve(Medicine medicine, Pharmacy pharmacy) async {
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    try {
      _requestId ??= FirebaseService.newReservationId();
      final id = await FirebaseService.addReservation(Reservation(id: _requestId!, medicineName: medicine.name,
        pharmacyName: pharmacy.name, pharmacyId: pharmacy.id, medicineId: medicine.id,
        reservedAt: '', status: ReservationStatus.reserved, quantity: _quantity,
        unitPrice: medicine.price, price: medicine.price * _quantity));
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context, true);
      messenger.showSnackBar(SnackBar(content: Text('تم تسجيل الحجز ${id.substring(0, id.length < 8 ? id.length : 8)}. تابع حالته من «حجوزاتي».')));
    } catch (error) { if (mounted) setState(() => _error = friendlyError(error)); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) => PopScope(canPop: !_busy,
    child: Scaffold(appBar: AppBar(title: const Text('تفاصيل الدواء')), body: AsyncData<Medicine?>(sourceKey: widget.medicine.id,
      streamFactory: () => FirebaseService.watchMedicine(widget.medicine.id), builder: (context, medicine) {
        if (medicine == null) return const EmptyState(title: 'لم يعد هذا الدواء في الدليل');
        return AsyncData<List<Pharmacy>>(streamFactory: FirebaseService.getPharmacies,
          builder: (context, pharmacies) => _screen(medicine, pharmacies));
      })));
  Widget _screen(Medicine medicine, List<Pharmacy> pharmacies) {
    final available = pharmacies.where((p) => p.has(medicine.id)).toList()..sort((a, b) {
      if (a.isOpen != b.isOpen) return a.isOpen ? -1 : 1;
      return a.name.compareTo(b.name);
    });
    Pharmacy? selected;
    for (final pharmacy in available) { if (pharmacy.id == _selectedId) selected = pharmacy; }
    final chosen = selected;
    final capacity = chosen == null ? 0 : chosen.qty(medicine.id).clamp(0, maxReservationQuantity).toInt();
    final canSubmit = chosen != null && chosen.isOpen && _quantity <= capacity && medicine.hasValidPrice && !_busy;

    return LayoutBuilder(builder: (context, constraints) {
      final sticky = constraints.maxHeight > 600 && MediaQuery.textScalerOf(context).scale(16) <= 24;
      final theme = Theme.of(context);
      final cs = theme.colorScheme;
      Widget summary() => Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 16, runSpacing: 8, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('الإجمالي', style: theme.textTheme.bodySmall),
              const SizedBox(height: 2),
              Text(medicine.hasValidPrice ? formatPrice(medicine.price * _quantity) : 'السعر غير متاح',
                style: theme.textTheme.titleLarge?.copyWith(color: cs.primary, fontWeight: FontWeight.w800)),
            ]),
            Text('$_quantity عبوة • الاستلام من الصيدلية', style: theme.textTheme.bodySmall),
          ]),
          const SizedBox(height: 16), FilledButton.icon(
            onPressed: canSubmit ? () => _reserve(medicine, chosen) : null,
            icon: _busy ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.shopping_bag_outlined),
            label: Text(_busy ? 'جارٍ تأكيد الحجز…' : chosen == null ? 'اختر صيدلية أولاً' : 'تأكيد الحجز')),
        ]));
      return Scaffold(
        bottomNavigationBar: sticky ? DecoratedBox(
          decoration: BoxDecoration(color: cs.surfaceContainerLow,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
            boxShadow: [BoxShadow(color: Colors.black.withAlpha(9), blurRadius: 20, offset: const Offset(0, -4))]),
          child: SafeArea(top: false, child: Material(
            color: cs.surfaceContainerLow,
            child: Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800), child: summary()))))) : null,
        body: SafeArea(bottom: !sticky, child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(padding: const EdgeInsets.all(20), children: [
            DawaaCard(
              padding: const EdgeInsets.all(22),
              gradient: LinearGradient(begin: AlignmentDirectional.topStart, end: AlignmentDirectional.bottomEnd,
                colors: [cs.primaryContainer, cs.surfaceContainerLow]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  MedicineIcon(medicine: medicine, size: 32), const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(medicine.name, style: theme.textTheme.headlineSmall),
                    if (medicine.dose.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6),
                      child: Text(medicine.dose, style: theme.textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant))),
                  ])),
                ]),
                const SizedBox(height: 22),
                Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
                  color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cs.outlineVariant)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (medicine.hasValidPrice) PriceTag(price: medicine.price, oldPrice: medicine.oldPrice, large: true)
                    else const AppNotice('السعر غير صالح للحجز. يحتاج إلى مراجعة الصيدلية.', isError: true),
                    const SizedBox(height: 6), Text('السعر لعبوة واحدة حسب دليل المنصة.', style: theme.textTheme.bodySmall),
                  ])),
                if (medicine.description.isNotEmpty) ...[const SizedBox(height: 20), Text(medicine.description)],
              ])),
            const SizedBox(height: 16), AppNotice(medicine.requiresPrescription
              ? 'يلزم إبراز وصفة صالحة للصيدلي عند الاستلام. الحجز لا يعني الموافقة على صرف الدواء.'
              : 'تحقق مع الصيدلي من ملاءمة الدواء وطريقة استخدامه. بيانات الدليل ليست تشخيصاً أو وصفة.'),
            const SizedBox(height: 28), const SectionHeader(title: '1. اختر الصيدلية'),
            const SizedBox(height: 14),
            if (available.isEmpty) const AppNotice('الدواء غير متوفر حالياً ضمن المخزون الموثّق بمعرّفات الأدوية.'),
            for (final pharmacy in available) Padding(padding: const EdgeInsets.only(bottom: 12),
              child: Semantics(selected: pharmacy.id == _selectedId, button: true,
                child: DawaaCard(onTap: !_busy && pharmacy.isOpen ? () => _select(pharmacy, medicine) : null,
                  color: pharmacy.id == _selectedId ? cs.primaryContainer : null,
                  borderColor: pharmacy.id == _selectedId ? cs.primary : null,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Padding(padding: const EdgeInsets.only(top: 4), child: Icon(
                      pharmacy.id == _selectedId ? Icons.check_circle_rounded : Icons.radio_button_off,
                      color: pharmacy.id == _selectedId ? cs.primary : cs.onSurfaceVariant)),
                    const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(pharmacy.name, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4), Text(pharmacy.area, style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                      const SizedBox(height: 8), Text('المتاح: ${pharmacy.qty(medicine.id)} عبوة • ${pharmacy.isOpen ? 'مفتوحة للحجز' : 'مغلقة حالياً'}'),
                    ])),
                  ])))),
            if (chosen != null) ...[
              TextButton.icon(onPressed: _busy ? null : () => callPhone(context, chosen.phone),
                icon: const Icon(Icons.phone_outlined), label: const Text('الاتصال بالصيدلية')),
              const SizedBox(height: 18), const SectionHeader(title: '2. حدّد الكمية'),
              const SizedBox(height: 14), DawaaCard(child: Wrap(spacing: 12, runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center, children: [
                  IconButton.filledTonal(tooltip: 'إنقاص الكمية', onPressed: !_busy && _quantity > 1 ? () => _setQuantity(_quantity - 1) : null,
                    icon: const Icon(Icons.remove)),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(12)),
                    child: Semantics(liveRegion: true, label: 'الكمية $_quantity', child: ExcludeSemantics(child: Text('$_quantity',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800))))),
                  IconButton.filledTonal(tooltip: 'زيادة الكمية', onPressed: !_busy && _quantity < capacity ? () => _setQuantity(_quantity + 1) : null,
                    icon: const Icon(Icons.add)),
                  Text('الحد المتاح للحجز: $capacity'),
                ])),
              if (_quantity > capacity || !chosen.isOpen) ...[const SizedBox(height: 12),
                const AppNotice('تغيّر المخزون أو أغلقت الصيدلية. عدّل الكمية أو اختر صيدلية أخرى.', isError: true)],
            ],
            if (_error != null) ...[const SizedBox(height: 16), AppNotice(_error!, isError: true)],
            const SizedBox(height: 20), Text('الحجز للاستلام من الصيدلية فقط. لا يوجد دفع إلكتروني أو توصيل مؤكد ضمن هذه الخطوة.',
              style: theme.textTheme.bodySmall),
            if (!sticky) summary(), const SizedBox(height: 20),
          ]),
        ))));
    });
  }
}
