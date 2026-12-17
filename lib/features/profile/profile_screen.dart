import 'package:flutter/material.dart';
import '../../firebase_service.dart';
import '../../core/errors.dart';
import '../../core/helpers.dart';
import '../../core/validation.dart';
import '../../core/widgets/app_notice.dart';
import '../../core/widgets/async_data.dart';
import '../../core/widgets/async_action_button.dart';
import '../../core/widgets/dawaa_card.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('حسابي')),
    body: AsyncData<Map<String, dynamic>>(sourceKey: FirebaseService.userId, streamFactory: FirebaseService.watchUserProfile,
      builder: (context, profile) {
        final name = profile['name'] is String ? profile['name'] as String : '';
        final phone = profile['phone'] is String ? profile['phone'] as String : '';
        return Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 700), child: ListView(
          padding: const EdgeInsets.all(20), children: [
            DawaaHero(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const ExcludeSemantics(child: Icon(Icons.account_circle_outlined, size: 44)),
              const SizedBox(height: 16),
              Text(name.isEmpty ? 'أكمل معلومات حسابك' : 'أهلاً، $name',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
            ])),
            const SizedBox(height: 16), DawaaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _InfoTile(label: 'الاسم', value: name.isEmpty ? 'غير محدد' : name, icon: Icons.person_outline),
              const Divider(), _InfoTile(label: 'البريد الإلكتروني', value: FirebaseService.userEmail ?? 'غير متاح',
                icon: Icons.mail_outline, ltr: true),
              const Divider(), _InfoTile(label: 'رقم الهاتف', value: phone.isEmpty ? 'غير محدد' : phone,
                icon: Icons.phone_outlined, ltr: phone.isNotEmpty),
            ])),
            if (validatePhone(phone) != null) ...[const SizedBox(height: 16),
              const AppNotice('أضف رقم هاتف صحيحاً قبل الحجز لتتمكن الصيدلية من التواصل معك.')],
            const SizedBox(height: 16), OutlinedButton.icon(onPressed: () => showDialog<void>(context: context,
              barrierDismissible: false, builder: (_) => _EditProfileDialog(name: name, phone: phone)),
              icon: const Icon(Icons.edit_outlined), label: const Text('تعديل الاسم والهاتف')),
            const SizedBox(height: 12), OutlinedButton.icon(onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SettingsScreen())), icon: const Icon(Icons.settings_outlined),
              label: const Text('المظهر والإعدادات')),
            const SizedBox(height: 24), AsyncActionButton(label: 'تسجيل الخروج', icon: Icons.logout,
              outlined: true, onPressed: () => signOutAndResetNavigation(context)),
          ])));
      }));
}
class _InfoTile extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final bool ltr;
  const _InfoTile({required this.label, required this.value, required this.icon, this.ltr = false});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [DawaaIconTile(icon: icon, size: 42), const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall), const SizedBox(height: 4),
        SelectableText(value, textDirection: ltr ? TextDirection.ltr : null,
          style: Theme.of(context).textTheme.titleSmall),
      ])),
    ]));
}
class _EditProfileDialog extends StatefulWidget {
  final String name, phone;
  const _EditProfileDialog({required this.name, required this.phone});
  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}
class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _phone;
  bool _busy = false;
  String? _error;
  @override
  void initState() { super.initState(); _name = TextEditingController(text: widget.name); _phone = TextEditingController(text: widget.phone); }
  @override
  void dispose() { _name.dispose(); _phone.dispose(); super.dispose(); }
  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() { _busy = true; _error = null; });
    try {
      await FirebaseService.updateUserProfile(name: _name.text, phone: _phone.text);
      if (mounted) Navigator.pop(context);
    } catch (error) { if (mounted) setState(() => _error = friendlyError(error)); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) => PopScope(canPop: !_busy, child: AlertDialog(icon: const Icon(Icons.manage_accounts_outlined), title: const Text('تعديل الحساب'),
    content: SingleChildScrollView(child: Form(key: _form, child: Column(mainAxisSize: MainAxisSize.min, children: [
      TextFormField(controller: _name, enabled: !_busy, validator: (v) => requiredText(v, label: 'الاسم'),
        decoration: const InputDecoration(labelText: 'الاسم', prefixIcon: Icon(Icons.person_outline))),
      const SizedBox(height: 16), TextFormField(controller: _phone, enabled: !_busy, validator: validatePhone,
        keyboardType: TextInputType.phone, textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: 'الهاتف', prefixIcon: Icon(Icons.phone_outlined))),
      if (_error != null) ...[const SizedBox(height: 16), AppNotice(_error!, isError: true)],
    ]))), actions: [TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text('رجوع')),
      FilledButton(onPressed: _busy ? null : _save, child: Text(_busy ? 'جارٍ الحفظ…' : 'حفظ التعديلات'))]));
}
