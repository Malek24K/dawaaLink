import 'package:flutter/material.dart';
import '../../core/errors.dart';
import '../../core/helpers.dart';
import '../../core/validation.dart';
import '../../core/widgets/app_notice.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/dawaa_card.dart';
import '../../firebase_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController(), _password = TextEditingController(), _confirm = TextEditingController();
  final _name = TextEditingController(), _phone = TextEditingController();
  final _pharmacy = TextEditingController(), _area = TextEditingController();
  bool _register = false, _pharmacist = false, _busy = false, _obscure = true, _attempted = false;
  String? _error;
  @override
  void dispose() {
    for (final c in [_email, _password, _confirm, _name, _phone, _pharmacy, _area]) { c.dispose(); }
    super.dispose();
  }
  Future<void> _submit() async {
    if (_busy) return;
    setState(() { _attempted = true; _error = null; });
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      if (_register) {
        await FirebaseService.registerAccount(email: _email.text, password: _password.text,
          name: _name.text, phone: _phone.text,
          pharmacyName: _pharmacist ? _pharmacy.text : null, area: _pharmacist ? _area.text : null);
      } else {
        await FirebaseService.signInWithEmail(email: _email.text, password: _password.text);
      }
      // Root AuthGate owns navigation; never push duplicate application shells.
    } catch (error) { if (mounted) setState(() => _error = friendlyError(error)); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  Future<void> _resetPassword() async {
    if (_busy) return;
    if (validateEmail(_email.text) != null) {
      setState(() => _error = 'اكتب بريدك الإلكتروني في الحقل أولاً، ثم اضغط استعادة كلمة المرور.'); return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      await FirebaseService.resetPassword(_email.text);
      if (mounted) showSuccess(context, 'إن كان البريد مسجّلاً ومؤهلاً، فستصلك رسالة الاستعادة. راجع البريد غير المرغوب أيضاً.');
    } catch (error) { if (mounted) setState(() => _error = friendlyError(error)); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  Widget _field(TextEditingController controller, String label, {String? Function(String?)? validator,
    TextInputType? keyboardType, bool ltr = false, Iterable<String>? autofillHints}) => Padding(
      padding: const EdgeInsets.only(bottom: 16), child: TextFormField(controller: controller,
        enabled: !_busy, keyboardType: keyboardType, textDirection: ltr ? TextDirection.ltr : null,
        textInputAction: TextInputAction.next, validator: validator, autofillHints: autofillHints,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(
          keyboardType == TextInputType.emailAddress ? Icons.mail_outline
            : keyboardType == TextInputType.phone ? Icons.phone_outlined
            : controller == _pharmacy ? Icons.local_pharmacy_outlined
            : controller == _area ? Icons.location_on_outlined : Icons.person_outline))));

  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(
    child: LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 980 && MediaQuery.textScalerOf(context).scale(16) <= 24;
      final introduction = DawaaHero(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const BrandMark(size: 62),
          const SizedBox(height: 24),
          Text(_register ? 'ابدأ مع دواء لينك' : 'أهلاً بعودتك',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white)),
          const SizedBox(height: 10),
          const Text('ابحث عن الدواء، تحقّق من توفره، وتابع حجزك في مكان واحد.',
            style: TextStyle(color: Color(0xFFE2F1ED), height: 1.8)),
        ]),
      );
      final form = DawaaCard(
        padding: EdgeInsets.all(constraints.maxWidth < 400 ? 18 : 28),
        child: AutofillGroup(child: Form(
          key: _form, autovalidateMode: _attempted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SegmentedButton<bool>(showSelectedIcon: false,
              segments: const [ButtonSegment(value: false, label: Text('دخول')),
                ButtonSegment(value: true, label: Text('حساب جديد'))], selected: {_register},
              onSelectionChanged: _busy ? null : (values) => setState(() {
                _register = values.first; _error = null; _attempted = false;
              })),
            const SizedBox(height: 28),
            if (_error != null) ...[AppNotice(_error!, isError: true), const SizedBox(height: 16)],
            if (_register) ...[
              _field(_name, 'الاسم', validator: (v) => requiredText(v, label: 'الاسم'), autofillHints: const [AutofillHints.name]),
              _field(_phone, 'رقم الهاتف', validator: validatePhone, keyboardType: TextInputType.phone,
                ltr: true, autofillHints: const [AutofillHints.telephoneNumber]),
            ],
            _field(_email, 'البريد الإلكتروني', validator: validateEmail, keyboardType: TextInputType.emailAddress,
              ltr: true, autofillHints: const [AutofillHints.email]),
            TextFormField(controller: _password, enabled: !_busy, obscureText: _obscure,
              textDirection: TextDirection.ltr, autocorrect: false, enableSuggestions: false,
              autofillHints: [_register ? AutofillHints.newPassword : AutofillHints.password],
              textInputAction: _register ? TextInputAction.next : TextInputAction.done,
              onFieldSubmitted: (_) { if (!_register) _submit(); },
              validator: (value) => (value == null || value.isEmpty) ? 'أدخل كلمة المرور.'
                : _register && value.length < 8 ? 'استخدم 8 أحرف على الأقل.' : null,
              decoration: InputDecoration(labelText: 'كلمة المرور', prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(tooltip: _obscure ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
                  onPressed: _busy ? null : () => setState(() => _obscure = !_obscure),
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined)))),
            if (_register) ...[
              const SizedBox(height: 16), TextFormField(controller: _confirm, enabled: !_busy,
                obscureText: _obscure, textDirection: TextDirection.ltr, autocorrect: false, enableSuggestions: false,
                decoration: const InputDecoration(labelText: 'تأكيد كلمة المرور', prefixIcon: Icon(Icons.lock_outline)),
                validator: (value) => value != _password.text ? 'كلمتا المرور غير متطابقتين.' : null),
              const SizedBox(height: 16), SwitchListTile.adaptive(contentPadding: EdgeInsets.zero,
                title: const Text('التسجيل كصيدلية'), value: _pharmacist,
                onChanged: _busy ? null : (value) => setState(() => _pharmacist = value)),
              if (_pharmacist) ...[
                _field(_pharmacy, 'اسم الصيدلية', validator: (v) => requiredText(v, label: 'اسم الصيدلية')),
                _field(_area, 'المنطقة والعنوان المختصر', validator: (v) => requiredText(v, label: 'المنطقة')),
                const AppNotice('تبدأ الصيدلية بحالة مغلقة ومخزون فارغ، ولن تظهر للعملاء أو تستقبل الحجوزات قبل اعتمادها من مسؤول المنصة.'),
              ],
            ] else Align(alignment: AlignmentDirectional.centerEnd,
              child: TextButton(onPressed: _busy ? null : _resetPassword, child: const Text('استعادة كلمة المرور'))),
            const SizedBox(height: 24), FilledButton(onPressed: _busy ? null : _submit,
              child: Text(_busy ? 'جارٍ التنفيذ…' : _register ? 'إنشاء الحساب' : 'تسجيل الدخول')),
            const SizedBox(height: 20), Text('الحجز لا يغني عن مراجعة الصيدلي، ولا يؤكد ملاءمة الدواء لحالتك.',
              style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ]),
        )),
      );
      return Center(child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: wide ? 40 : 20, vertical: 24),
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: wide ? 1080 : 520),
          child: wide
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 5, child: introduction), const SizedBox(width: 28), Expanded(flex: 6, child: form),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                introduction, const SizedBox(height: 20), form,
              ])),
      ));
    }),
  ));
}
