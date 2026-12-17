import 'package:flutter/material.dart';
import '../../firebase_service.dart';
import '../../models.dart';
import '../../core/errors.dart';
import '../../core/validation.dart';
import '../../core/widgets/app_notice.dart';
import '../../core/widgets/async_data.dart';
import '../../core/widgets/filter_results_layout.dart';
import '../../core/widgets/catalog_cards.dart';
import '../../core/widgets/empty_state.dart';

class InventoryTab extends StatefulWidget {
  final Pharmacy pharmacy;
  const InventoryTab({super.key, required this.pharmacy});
  @override
  State<InventoryTab> createState() => _InventoryTabState();
}
class _InventoryTabState extends State<InventoryTab> {
  final _search = TextEditingController();
  String _query = '';
  bool _stockOnly = false;
  @override
  void dispose() { _search.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AsyncData<List<Medicine>>(streamFactory: FirebaseService.getMedicines,
    builder: (context, medicines) {
      final knownIds = medicines.map((m) => m.id).toSet();
      final legacyCount = widget.pharmacy.stock.keys.where((id) => !knownIds.contains(id)).length;
      final rows = medicines.where((m) => m.matches(_query) && (!_stockOnly || widget.pharmacy.has(m.id))).toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      return FilterResultsLayout(filters: [
        Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(controller: _search, onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(labelText: 'ابحث في الدليل لإضافة مخزون أو تعديله', prefixIcon: Icon(Icons.search))),
          const SizedBox(height: 8), Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            FilterChip(avatar: const Icon(Icons.inventory_2_outlined, size: 18), label: const Text('مخزوني فقط'), selected: _stockOnly, onSelected: (v) => setState(() => _stockOnly = v)),
            OutlinedButton.icon(onPressed: () => showDialog<void>(context: context, barrierDismissible: false,
              builder: (_) => _AddMedicineDialog(pharmacyId: widget.pharmacy.id)),
              icon: const Icon(Icons.add), label: const Text('إضافة دواء جديد للدليل')),
          ]),
          if (legacyCount > 0) ...[const SizedBox(height: 8), AppNotice(
            'يوجد $legacyCount سجل مخزون بمعرّف غير معروف أو اسم قديم. يلزم مراجعته مع المسؤول؛ لا يُحتسب تلقائياً ضمن التوفر.', isError: true)],
        ])),
        ], results: rows.isEmpty ? const EmptyState(title: 'لا توجد أدوية مطابقة',
          message: 'أزل الفلتر أو ابحث بالاسم والتركيز قبل إضافة دواء جديد لتجنب التكرار.')
          : ListView.separated(padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), itemCount: rows.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12), itemBuilder: (context, index) {
              final medicine = rows[index];
              return MedicineListCard(medicine: medicine, quantity: widget.pharmacy.qty(medicine.id),
                onTap: () => showDialog<void>(context: context, barrierDismissible: false,
                  builder: (_) => _StockDialog(pharmacyId: widget.pharmacy.id, medicine: medicine,
                    expectedQuantity: widget.pharmacy.qty(medicine.id))));
            }),
      );
    });
}
class _StockDialog extends StatefulWidget {
  final String pharmacyId;
  final Medicine medicine;
  final int expectedQuantity;
  const _StockDialog({required this.pharmacyId, required this.medicine, required this.expectedQuantity});
  @override
  State<_StockDialog> createState() => _StockDialogState();
}
class _StockDialogState extends State<_StockDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _quantity;
  bool _busy = false;
  String? _error;
  @override
  void initState() { super.initState(); _quantity = TextEditingController(text: '${widget.expectedQuantity}'); }
  @override
  void dispose() { _quantity.dispose(); super.dispose(); }
  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() { _busy = true; _error = null; });
    try {
      await FirebaseService.setMedicineStock(pharmacyId: widget.pharmacyId, medicineId: widget.medicine.id,
        quantity: parseQuantity(_quantity.text)!, expectedQuantity: widget.expectedQuantity);
      if (mounted) Navigator.pop(context);
    } catch (error) { if (mounted) setState(() => _error = friendlyError(error)); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) => PopScope(canPop: !_busy, child: AlertDialog(
    icon: const Icon(Icons.inventory_2_outlined),
    title: Text('مخزون ${widget.medicine.name}'), content: SingleChildScrollView(child: Form(key: _form,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('أدخل العدد النهائي للعبوات المتاحة، وليس مقدار الزيادة. لا يشمل العدد العبوات المخصصة للحجوزات.'),
        const SizedBox(height: 16), TextFormField(controller: _quantity, enabled: !_busy, autofocus: true,
          keyboardType: TextInputType.number, textDirection: TextDirection.ltr,
          decoration: const InputDecoration(labelText: 'الكمية المتاحة', prefixIcon: Icon(Icons.inventory_2_outlined)),
          validator: (v) => parseQuantity(v ?? '') == null ? 'أدخل عدداً صحيحاً بين 0 و1000000.' : null),
        const SizedBox(height: 12), const Text('إذا تغيّر المخزون أثناء فتح النافذة، سيُطلب منك إغلاقها وفتحها مجدداً قبل الحفظ.'),
        if (_error != null) ...[const SizedBox(height: 16), AppNotice(_error!, isError: true)],
      ]))), actions: [TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text('رجوع')),
      FilledButton(onPressed: _busy ? null : _save, child: Text(_busy ? 'جارٍ الحفظ…' : 'حفظ الكمية'))]));
}
class _AddMedicineDialog extends StatefulWidget {
  final String pharmacyId;
  const _AddMedicineDialog({required this.pharmacyId});
  @override
  State<_AddMedicineDialog> createState() => _AddMedicineDialogState();
}
class _AddMedicineDialogState extends State<_AddMedicineDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _dose = TextEditingController(), _description = TextEditingController();
  final _price = TextEditingController(), _quantity = TextEditingController(text: '0');
  MedicineCategory _category = MedicineCategory.medicines;
  bool _prescription = true, _busy = false;
  String? _error;
  @override
  void dispose() { for (final c in [_name, _dose, _description, _price, _quantity]) { c.dispose(); } super.dispose(); }
  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() { _busy = true; _error = null; });
    try {
      await FirebaseService.addMedicine(Medicine(id: '', name: _name.text.trim(), dose: _dose.text.trim(),
        category: _category.label, description: _description.text.trim(), price: parsePrice(_price.text)!,
        icon: '💊', availableInPharmacies: const [], requiresPrescription: _prescription),
        pharmacyId: widget.pharmacyId, initialQuantity: parseQuantity(_quantity.text)!);
      if (mounted) Navigator.pop(context);
    } catch (error) { if (mounted) setState(() => _error = friendlyError(error)); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) => PopScope(canPop: !_busy, child: AlertDialog(
    icon: const Icon(Icons.medication_outlined),
    title: const Text('إضافة دواء إلى الدليل'), content: SizedBox(width: 560, child: SingleChildScrollView(
      child: Form(key: _form, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const AppNotice('ابحث في الدليل أولاً. إنشاء سجل جديد لا يغيّر دواءً موجوداً. يجب أن يراجع مختص الوصف والتركيز ومتطلبات الوصفة.'),
        const SizedBox(height: 16), TextFormField(controller: _name, enabled: !_busy,
          validator: (v) => requiredText(v, label: 'اسم الدواء'), decoration: const InputDecoration(labelText: 'اسم الدواء')),
        const SizedBox(height: 14), TextFormField(controller: _dose, enabled: !_busy,
          validator: (v) => requiredText(v, label: 'التركيز / حجم العبوة', max: 80),
          decoration: const InputDecoration(labelText: 'التركيز / حجم العبوة')),
        const SizedBox(height: 14), DropdownButtonFormField<MedicineCategory>(value: _category,
          isExpanded: true, decoration: const InputDecoration(labelText: 'الفئة'),
          items: [for (final c in MedicineCategory.values) DropdownMenuItem(value: c, child: Text(c.label))],
          onChanged: _busy ? null : (value) { if (value != null) setState(() => _category = value); }),
        const SizedBox(height: 14), TextFormField(controller: _price, enabled: !_busy, textDirection: TextDirection.ltr,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'سعر العبوة في الدليل (ل.س)', helperText: 'مثال: 2500 أو 2500.50'),
          validator: (v) => parsePrice(v ?? '') == null ? 'أدخل سعراً موجباً، وبحد أقصى منزلتان عشريتان.' : null),
        const SizedBox(height: 14), TextFormField(controller: _quantity, enabled: !_busy, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'مخزونك الابتدائي'), textDirection: TextDirection.ltr,
          validator: (v) => parseQuantity(v ?? '') == null ? 'أدخل كمية صحيحة غير سالبة.' : null),
        const SizedBox(height: 14), TextFormField(controller: _description, enabled: !_busy, maxLines: 3, maxLength: 1000,
          decoration: const InputDecoration(labelText: 'وصف موثّق (اختياري)', alignLabelWithHint: true)),
        CheckboxListTile(contentPadding: EdgeInsets.zero, title: const Text('يتطلب وصفة طبية'), value: _prescription,
          onChanged: _busy ? null : (value) => setState(() => _prescription = value ?? true)),
        if (_error != null) AppNotice(_error!, isError: true),
      ])))), actions: [TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text('رجوع')),
        FilledButton(onPressed: _busy ? null : _save, child: Text(_busy ? 'جارٍ الحفظ…' : 'إضافة الدواء'))]));
}
