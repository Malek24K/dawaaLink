import 'search_utils.dart';

const maxReservationQuantity = 99;
const maxStockQuantity = 1000000;

String? requiredText(String? value, {String label = 'هذا الحقل', int max = 120}) {
  if (value == null || value.trim().isEmpty) return '$label مطلوب';
  if (value.trim().length > max) return 'الحد الأقصى $max حرفاً';
  return null;
}

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.length > 254 || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
    return 'أدخل بريداً إلكترونياً صالحاً';
  }
  return null;
}

String? validatePhone(String? value) {
  final phone = normalizeDigits(value ?? '').replaceAll(RegExp(r'[\s()\-]'), '');
  if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(phone)) {
    return 'أدخل رقم هاتف من 7 إلى 15 رقماً، مع رمز البلد عند الحاجة';
  }
  return null;
}

int? parseQuantity(String value, {bool allowZero = true}) {
  final text = normalizeDigits(value).trim();
  if (!RegExp(r'^[0-9]+$').hasMatch(text)) return null;
  final number = int.tryParse(text);
  if (number == null || number > maxStockQuantity || number < (allowZero ? 0 : 1)) {
    return null;
  }
  return number;
}

double? parsePrice(String value) {
  final text = normalizeDigits(value).trim().replaceAll('٫', '.').replaceAll('٬', '');
  // Ambiguous comma separators are rejected rather than silently mispriced.
  if (!RegExp(r'^[0-9]+(\.[0-9]{1,2})?$').hasMatch(text)) return null;
  final number = double.tryParse(text);
  if (number == null || !number.isFinite || number <= 0 || number > 1000000000) {
    return null;
  }
  return number;
}
