import 'package:flutter/material.dart';
import '../../core/app_settings.dart';
import '../../core/errors.dart';
import '../../core/widgets/app_notice.dart';
import '../../core/widgets/dawaa_card.dart';
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false;
  String? _error;
  Future<void> _setTheme(ThemeMode mode) async {
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    try { await AppSettings.setThemeMode(mode); }
    catch (error) { if (mounted) setState(() => _error = friendlyError(error)); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('الإعدادات')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 700), child: ListView(
      padding: const EdgeInsets.all(20), children: [
        const Align(alignment: AlignmentDirectional.centerStart,
          child: DawaaIconTile(icon: Icons.palette_outlined, size: 56)),
        const SizedBox(height: 16),
        Text('مظهر التطبيق', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8), const Text('يُحفظ هذا التفضيل على جهازك ولا يغيّر بيانات حسابك.'),
        const SizedBox(height: 16), ValueListenableBuilder<ThemeMode>(valueListenable: AppSettings.themeMode,
          builder: (context, selected, _) => DawaaCard(child: Column(children: [
            for (final entry in const {ThemeMode.system: 'حسب إعداد الجهاز', ThemeMode.light: 'فاتح', ThemeMode.dark: 'داكن'}.entries)
              Padding(padding: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                leading: Icon(entry.key == ThemeMode.dark ? Icons.dark_mode_outlined : entry.key == ThemeMode.light
                  ? Icons.light_mode_outlined : Icons.settings_suggest_outlined),
                title: Text(entry.value), trailing: selected == entry.key ? const Icon(Icons.check_circle_outline) : null,
                selected: selected == entry.key, enabled: !_busy, onTap: () => _setTheme(entry.key))),
          ]))),
        if (_error != null) ...[const SizedBox(height: 16), AppNotice(_error!, isError: true)],
        const SizedBox(height: 24), Text('اللغة', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8), const AppNotice('العربية هي اللغة المتاحة حالياً. لم نضف خيار لغة لا يعمل.'),
        const SizedBox(height: 24), Text('عن الخدمة', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8), const Text('دواء لينك يساعدك على متابعة التوفر والحجوزات. الحجز ليس وصفة طبية، والتوصيل يحتاج تنسيقاً مباشراً مع الصيدلية.'),
      ]))));
}
