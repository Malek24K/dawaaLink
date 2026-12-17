import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../firebase_service.dart';
import 'errors.dart';
import 'formatters.dart';
import 'search_utils.dart';

String fmtPrice(double price) => formatPrice(price);
void showError(BuildContext context, String message) => showSnack(context, message, error: true);
void showSuccess(BuildContext context, String message) => showSnack(context, message);
void showSnack(BuildContext context, String message, {bool error = false}) {
  if (!context.mounted) return;
  final cs = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    backgroundColor: error ? cs.errorContainer : cs.inverseSurface,
    content: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(error ? Icons.error_outline : Icons.check_circle_outline,
        color: error ? cs.onErrorContainer : cs.onInverseSurface), const SizedBox(width: 10),
      Expanded(child: Text(message, style: TextStyle(color: error ? cs.onErrorContainer : cs.onInverseSurface))),
    ]),
  ));
}
Future<void> callPhone(BuildContext context, String phone) async {
  final number = normalizeDigits(phone).replaceAll(RegExp(r'[\s()\-]'), '');
  if (!RegExp(r'^\+?\d{7,15}$').hasMatch(number)) {
    showError(context, 'رقم هاتف الصيدلية غير صالح أو غير متاح.'); return;
  }
  try {
    final opened = await launchUrl(Uri(scheme: 'tel', path: number));
    if (!opened && context.mounted) showError(context, 'تعذّر فتح تطبيق الاتصال على هذا الجهاز. الرقم: $number');
  } catch (_) {
    if (context.mounted) showError(context, 'تعذّر فتح تطبيق الاتصال. الرقم: $number');
  }
}
Future<bool> confirmAction(BuildContext context, {required String title, required String message,
  String confirmLabel = 'تأكيد'}) async => await showDialog<bool>(context: context,
    builder: (dialogContext) => AlertDialog(title: Text(title), content: Text(message), actions: [
      TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('رجوع')),
      FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(confirmLabel)),
    ])) ?? false;
Future<void> signOutAndResetNavigation(BuildContext context) async {
  final confirmed = await confirmAction(context, title: 'تسجيل الخروج',
    message: 'هل تريد تسجيل الخروج من هذا الجهاز؟', confirmLabel: 'تسجيل الخروج');
  if (!confirmed || !context.mounted) return;
  final navigator = Navigator.of(context);
  try {
    await FirebaseService.signOut();
    if (navigator.mounted) navigator.popUntil((route) => route.isFirst);
  } catch (error) { if (context.mounted) showError(context, friendlyError(error)); }
}
