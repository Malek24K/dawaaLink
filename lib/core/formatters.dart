String formatNumber(num value, {int decimals = 0}) {
  if (!value.isFinite) return '—';
  final parts = value.toStringAsFixed(decimals).split('.');
  final whole = parts.first.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]},',
  );
  return parts.length == 1 ? whole : '$whole.${parts[1]}';
}

String formatPrice(double value, {String currency = 'ل.س'}) {
  if (!value.isFinite || value < 0) return 'السعر غير متاح';
  final decimals = (value - value.roundToDouble()).abs() < 0.001 ? 0 : 2;
  return '${formatNumber(value, decimals: decimals)} $currency';
}

String formatDateTime(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '${local.day}/${local.month}/${local.year} · $hour:$minute';
}
