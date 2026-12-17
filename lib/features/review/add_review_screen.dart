import 'package:flutter/material.dart';
import '../../firebase_service.dart';
import '../../core/errors.dart';
import '../../core/widgets/app_notice.dart';
import '../../core/widgets/dawaa_card.dart';
class AddReviewScreen extends StatefulWidget {
  final String pharmacyId, pharmacyName;
  const AddReviewScreen({super.key, required this.pharmacyId, required this.pharmacyName});
  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}
class _AddReviewScreenState extends State<AddReviewScreen> {
  final _comment = TextEditingController();
  int _rating = 0;
  bool _busy = false;
  String? _error;
  @override
  void dispose() { _comment.dispose(); super.dispose(); }
  Future<void> _submit() async {
    if (_busy) return;
    if (_rating == 0) { setState(() => _error = 'اختر عدد النجوم أولاً.'); return; }
    setState(() { _busy = true; _error = null; });
    try {
      await FirebaseService.submitReview(pharmacyId: widget.pharmacyId, rating: _rating, comment: _comment.text);
      if (mounted) {
        final messenger = ScaffoldMessenger.of(context); Navigator.pop(context, true);
        messenger.showSnackBar(const SnackBar(content: Text('تم حفظ تقييمك.')));
      }
    } catch (error) { if (mounted) setState(() => _error = friendlyError(error)); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) => PopScope(canPop: !_busy, child: Scaffold(
    appBar: AppBar(title: const Text('تقييم الصيدلية')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 700), child: ListView(
      padding: const EdgeInsets.all(20), children: [
        DawaaHero(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const ExcludeSemantics(child: Icon(Icons.reviews_outlined, size: 36)),
          const SizedBox(height: 16),
          Text(widget.pharmacyName, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
          const SizedBox(height: 12),
          const Text('قيّم تجربة الخدمة بعد استلام طلبك. لديك تقييم واحد لكل صيدلية، وإرساله مجدداً يحدّث تقييمك السابق.'),
        ])),
        const SizedBox(height: 20), DawaaCard(child: Column(children: [
        Wrap(alignment: WrapAlignment.center, spacing: 4, runSpacing: 8, children: [for (int i = 1; i <= 5; i++)
          Semantics(selected: i == _rating, child: IconButton(
            style: IconButton.styleFrom(
              backgroundColor: i <= _rating ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.surface,
              minimumSize: const Size(48, 48)),
            tooltip: '$i من 5 نجوم',
            onPressed: _busy ? null : () => setState(() => _rating = i),
            icon: Icon(i <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
              size: 32, color: Theme.of(context).colorScheme.primary))),
        ]),
        const SizedBox(height: 12), Text(_rating == 0 ? 'لم تختر تقييماً بعد' : 'تقييمك: $_rating من 5', textAlign: TextAlign.center),
        ])),
        const SizedBox(height: 20), TextField(controller: _comment, enabled: !_busy, maxLength: 500, maxLines: 5,
          decoration: const InputDecoration(labelText: 'تعليق اختياري', alignLabelWithHint: true)),
        const AppNotice('التقييم ظاهر للآخرين باسمك في ملف الحساب. لا تكتب رقم هاتفك أو تشخيصاً أو تفاصيل صحية خاصة.'),
        if (_error != null) ...[const SizedBox(height: 16), AppNotice(_error!, isError: true)],
        const SizedBox(height: 20), FilledButton(onPressed: _busy ? null : _submit,
          child: Text(_busy ? 'جارٍ الحفظ…' : 'حفظ التقييم')),
      ])))));
}
