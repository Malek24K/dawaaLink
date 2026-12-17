import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/ollama_services.dart';
import '../../firebase_service.dart';
import '../../models.dart';
import '../../core/search_utils.dart';
import '../../core/widgets/async_data.dart';
import '../../core/widgets/filter_results_layout.dart';
import '../../core/widgets/catalog_cards.dart';
import '../../core/widgets/category_chip.dart';
import '../../core/widgets/empty_state.dart';
import '../medicine/medicine_detail_screen.dart';
import '../pharmacy/pharmacy_detail_screen.dart';

enum SearchScope { medicines, pharmacies }
class YouthSearchScreen extends StatefulWidget {
  final String initialQuery;
  final MedicineCategory? initialCategory;
  final SearchScope initialScope;
  const YouthSearchScreen({super.key, this.initialQuery = '', this.initialCategory,
    this.initialScope = SearchScope.medicines});
  @override
  State<YouthSearchScreen> createState() => _YouthSearchScreenState();
}
class _YouthSearchScreenState extends State<YouthSearchScreen> {
  late final TextEditingController _controller;
  late String _query;
  late SearchScope _scope;
  MedicineCategory? _category;
  Timer? _debounce;
  bool _availableOnly = false, _openOnly = false, _sortPrice = false;
  @override
  void initState() {
    super.initState(); _controller = TextEditingController(text: widget.initialQuery);
    _query = widget.initialQuery; _category = widget.initialCategory; _scope = widget.initialScope;
  }
  @override
  void dispose() { _debounce?.cancel(); _controller.dispose(); super.dispose(); }
  void _search(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () { if (mounted) setState(() => _query = value); });
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('البحث')),
    body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1000),
      child: FilterResultsLayout(filters: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 16), child: TextField(
          controller: _controller, onChanged: _search, textInputAction: TextInputAction.search,
          onSubmitted: (value) { _debounce?.cancel(); setState(() => _query = value); },
          decoration: InputDecoration(labelText: _scope == SearchScope.medicines ? 'اسم الدواء أو تركيزه' : 'اسم الصيدلية أو المنطقة',
            prefixIcon: const Icon(Icons.search), suffixIcon: IconButton(tooltip: 'مسح البحث',
              onPressed: () { _debounce?.cancel(); _controller.clear(); setState(() => _query = ''); },
              icon: const Icon(Icons.close))))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: SegmentedButton<SearchScope>(showSelectedIcon: false,
          segments: const [ButtonSegment(value: SearchScope.medicines, icon: Icon(Icons.medication_outlined), label: Text('أدوية')),
            ButtonSegment(value: SearchScope.pharmacies, icon: Icon(Icons.local_pharmacy_outlined), label: Text('صيدليات'))], selected: {_scope},
          onSelectionChanged: (value) => setState(() => _scope = value.first))),
        const SizedBox(height: 8),
        if (_scope == SearchScope.medicines)
          CategoryChipsRow(selected: _category, onSelect: (value) => setState(() => _category = value)),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Wrap(spacing: 8, runSpacing: 4, children: [
          if (_scope == SearchScope.medicines) ...[
            ActionChip(
              label: const Text('تجربة Ollama'),
              onPressed: () async {
                try {
                  final vector = await createEmbedding('بدي قيس حرارتي بالبيت');

                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('نجح الاتصال — وصل ${vector.length} رقم')),
                  );
                } catch (error) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('تعذّر الاتصال: $error')),
                  );
                }
              },
            ),
            FilterChip(avatar: const Icon(Icons.check_circle_outline, size: 18), label: const Text('المتوفر فقط'), selected: _availableOnly,
              onSelected: (v) => setState(() => _availableOnly = v)),
            FilterChip(avatar: const Icon(Icons.sort_rounded, size: 18), label: const Text('الأقل سعراً'), selected: _sortPrice,
              onSelected: (v) => setState(() => _sortPrice = v)),
          ],
          FilterChip(avatar: const Icon(Icons.storefront_outlined, size: 18), label: const Text('صيدليات مفتوحة'), selected: _openOnly,
            onSelected: (v) => setState(() => _openOnly = v)),
        ])),
        ], results: AsyncData<List<Pharmacy>>(streamFactory: FirebaseService.getPharmacies,
          builder: (context, pharmacies) => _scope == SearchScope.pharmacies
            ? _pharmacies(pharmacies)
            : AsyncData<List<Medicine>>(streamFactory: FirebaseService.getMedicines,
              builder: (context, medicines) => _medicines(medicines, pharmacies))),
      ),
    ))));
  Widget _pharmacies(List<Pharmacy> all) {
    final rows = all.where((p) => (!_openOnly || p.isOpen) && matchesSearch(_query, [p.name, p.area])).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    if (rows.isEmpty) return const EmptyState(icon: Icons.search_off, title: 'لم نجد صيدليات مطابقة',
      message: 'جرّب منطقة أخرى أو ألغِ فلتر الصيدليات المفتوحة.');
    return _list(rows.length, (index) => PharmacyListCard(pharmacy: rows[index],
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PharmacyDetailScreen(pharmacy: rows[index])))));
  }
  Widget _medicines(List<Medicine> all, List<Pharmacy> pharmacies) {
    final counts = <String, int>{};
    for (final p in pharmacies) {
      if (_openOnly && !p.isOpen) continue;
      for (final entry in p.stock.entries) {
        if (entry.value > 0) counts[entry.key] = (counts[entry.key] ?? 0) + 1;
      }
    }
    final rows = all.where((m) => m.matches(_query) && (_category == null || m.categoryEnum == _category)
      && (!(_availableOnly || _openOnly) || (counts[m.id] ?? 0) > 0)).toList();
    rows.sort((a, b) {
      if (_sortPrice) {
        if (a.hasValidPrice != b.hasValidPrice) return a.hasValidPrice ? -1 : 1;
        final byPrice = a.price.compareTo(b.price);
        if (byPrice != 0) return byPrice;
      }
      return a.name.compareTo(b.name);
    });
    if (rows.isEmpty) return EmptyState(icon: Icons.search_off, title: 'لا توجد أدوية مطابقة',
      message: 'راجع الاسم والتركيز، أو جرّب إزالة الفلاتر. لا نعرض بيانات تجريبية بدل نتائج البحث.',
      actionLabel: 'إزالة الفلاتر', onAction: () => setState(() { _category = null; _availableOnly = false; _openOnly = false; }));
    return _list(rows.length, (index) => MedicineListCard(medicine: rows[index], pharmacyCount: counts[rows[index].id] ?? 0,
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MedicineDetailScreen(medicine: rows[index])))));
  }
  Widget _list(int count, Widget Function(int) card) => Column(children: [
    Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Align(alignment: AlignmentDirectional.centerStart, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(10)),
        child: Text('$count نتيجة', style: Theme.of(context).textTheme.labelMedium)))),
    Expanded(child: ListView.separated(key: PageStorageKey('search-${_scope.name}'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), itemCount: count,
      separatorBuilder: (_, __) => const SizedBox(height: 12), itemBuilder: (_, i) => card(i))),
  ]);
}
