/// Shared Arabic/English normalization; no backend or widget dependencies.
String normalizeDigits(String value) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  var result = value;
  for (var i = 0; i < 10; i++) {
    result = result.replaceAll(arabic[i], '$i').replaceAll(persian[i], '$i');
  }
  return result;
}

String normalizeSearchText(String value) {
  final cleaned = normalizeDigits(value)
      .toLowerCase()
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return cleaned;
}

bool matchesSearch(String query, Iterable<String> fields) {
  final normalized = normalizeSearchText(query);
  if (normalized.isEmpty) return true;
  final haystack = fields.map(normalizeSearchText).join(' ');
  return normalized.split(' ').every(haystack.contains);
}
