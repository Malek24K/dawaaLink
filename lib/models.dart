import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'core/search_utils.dart';

// Unknown persisted statuses are not treated as actionable new reservations.
enum ReservationStatus { reserved, preparing, ready, delivered, rejected, cancelled, unknown }

ReservationStatus parseReservationStatus(Object? value) {
  final text = value is String ? value.trim().toLowerCase() : '';
  return ReservationStatus.values.firstWhere(
    (status) => status.name == text, orElse: () => ReservationStatus.unknown,
  );
}

extension ReservationStatusX on ReservationStatus {
  String get label => switch (this) {
    ReservationStatus.reserved => 'بانتظار التأكيد',
    ReservationStatus.preparing => 'قيد التجهيز',
    ReservationStatus.ready => 'جاهز للاستلام',
    ReservationStatus.delivered => 'تم الاستلام',
    ReservationStatus.rejected => 'اعتذرت الصيدلية',
    ReservationStatus.cancelled => 'ملغى',
    ReservationStatus.unknown => 'حالة غير معروفة',
  };

  bool get isActive => this == ReservationStatus.reserved ||
      this == ReservationStatus.preparing || this == ReservationStatus.ready;

  bool get canCancel => this == ReservationStatus.reserved;

  bool canTransitionTo(ReservationStatus next) {
    if (this == next && this != ReservationStatus.unknown) return true;
    return switch (this) {
      ReservationStatus.reserved => [ReservationStatus.preparing, ReservationStatus.rejected, ReservationStatus.cancelled].contains(next),
      ReservationStatus.preparing => [ReservationStatus.ready, ReservationStatus.rejected].contains(next),
      ReservationStatus.ready => [ReservationStatus.delivered, ReservationStatus.rejected].contains(next),
      _ => false,
    };
  }

  Color get color => switch (this) {
    ReservationStatus.reserved => const Color(0xFF1D4ED8),
    ReservationStatus.preparing => const Color(0xFF92400E),
    ReservationStatus.ready => const Color(0xFF047857),
    ReservationStatus.delivered => const Color(0xFF475569),
    ReservationStatus.rejected => const Color(0xFFB91C1C),
    ReservationStatus.cancelled => const Color(0xFF475569),
    ReservationStatus.unknown => const Color(0xFF475569),
  };

  Color get bgColor => switch (this) {
    ReservationStatus.reserved => const Color(0xFFDBEAFE),
    ReservationStatus.preparing => const Color(0xFFFEF3C7),
    ReservationStatus.ready => const Color(0xFFD1FAE5),
    ReservationStatus.rejected => const Color(0xFFFEE2E2),
    _ => const Color(0xFFF1F5F9),
  };

  IconData get icon => switch (this) {
    ReservationStatus.reserved => Icons.schedule_rounded,
    ReservationStatus.preparing => Icons.inventory_2_outlined,
    ReservationStatus.ready => Icons.check_circle_outline,
    ReservationStatus.delivered => Icons.done_all_rounded,
    ReservationStatus.rejected => Icons.cancel_outlined,
    ReservationStatus.cancelled => Icons.block_rounded,
    ReservationStatus.unknown => Icons.help_outline,
  };
}

enum MedicineCategory {
  medicines(
      'أدوية',
      Icons.medication_rounded,
      Color(0xFF3B82F6),
      Color(0xFFDBEAFE),
      ['أدوية', 'دواء', 'medicines', 'medicine']),
  vitamins(
      'فيتامينات',
      Icons.local_florist_rounded,
      Color(0xFF10B981),
      Color(0xFFD1FAE5),
      ['فيتامينات', 'فيتامين', 'vitamins', 'vitamin']),
  painkillers(
      'مسكنات',
      Icons.healing_rounded,
      Color(0xFFEF4444),
      Color(0xFFFEE2E2),
      ['مسكنات', 'مسكن', 'painkillers', 'painkiller', 'مسكن آلام']),
  antibiotics(
      'مضادات حيوية',
      Icons.shield_moon_rounded,
      Color(0xFF8B5CF6),
      Color(0xFFEDE9FE),
      ['مضادات حيوية', 'مضاد حيوي', 'antibiotics', 'antibiotic']),
  skincare(
      'عناية بالبشرة',
      Icons.spa_rounded,
      Color(0xFFEC4899),
      Color(0xFFFCE7F3),
      ['عناية بالبشرة', 'بشرة', 'skincare', 'skin care']),
  devices(
      'أجهزة طبية',
      Icons.monitor_heart_rounded,
      Color(0xFF06B6D4),
      Color(0xFFCFFAFE),
      ['أجهزة طبية', 'أجهزة', 'مستلزمات طبية', 'devices', 'medical devices']),
  herbal(
      'أعشاب',
      Icons.grass_rounded,
      Color(0xFFF59E0B),
      Color(0xFFFEF3C7),
      ['أعشاب', 'عشبي', 'herbal', 'herbs']),
  baby(
      'أمومة وطفل',
      Icons.child_care_rounded,
      Color(0xFF14B8A6),
      Color(0xFFCCFBF1),
      ['أمومة وطفل', 'طفل', 'أدوية الأطفال', 'baby', 'mother and child']);

  final String label;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final List<String> aliases;

  const MedicineCategory(
      this.label, this.icon, this.color, this.bgColor, this.aliases);

  static String _normalize(String input) => normalizeSearchText(input).split(' ').map((word) =>
      word.startsWith('ال') && word.length > 2 ? word.substring(2) : word).join(' ');

  static MedicineCategory fromString(String? value) {
    if (value == null || value.trim().isEmpty) return medicines;
    final cleanVal = _normalize(value);
    for (var cat in values) {
      if (_normalize(cat.name) == cleanVal ||
          _normalize(cat.label) == cleanVal) {
        return cat;
      }
      if (cat.aliases.any((alias) => _normalize(alias) == cleanVal)) {
        return cat;
      }
    }
    return medicines;
  }
}

/// `stock` is the source of truth and must be keyed by medicine document ID.
/// Names and the legacy availableInPharmacies array never authorize a booking.
class Pharmacy {
  final String id, name, area, distance, phone;
  final double rating;
  final bool hasDelivery, isOpen, isVerified;
  final Map<String, int> stock;
  final List<String> categories;
  final String? imageUrl, ownerId;

  const Pharmacy({
    required this.id, required this.name, required this.area,
    required this.rating, required this.distance, required this.hasDelivery,
    required this.phone, required this.stock, required this.categories,
    this.isOpen = false, this.isVerified = false, this.imageUrl, this.ownerId,
  });

  int qty(String medicineId) => (stock[medicineId] ?? 0).clamp(0, 1000000).toInt();
  bool has(String medicineId) => qty(medicineId) > 0;

  factory Pharmacy.fromFirestore(DocumentSnapshot doc) =>
      Pharmacy.fromMap(doc.id, _documentMap(doc));

  factory Pharmacy.fromMap(String id, Map<String, dynamic> data) {
    final rawStock = data['stock'];
    final stock = <String, int>{};
    if (rawStock is Map) {
      for (final entry in rawStock.entries) {
        if (entry.key is String) {
          stock[entry.key as String] = _safeInt(entry.value, 0).clamp(0, 1000000).toInt();
        }
      }
    }
    return Pharmacy(
      id: id, name: _safeString(data['name'], 'صيدلية'), area: _safeString(data['area']),
      rating: (_safeDouble(data['rating']) ?? 0).clamp(0, 5).toDouble(),
      distance: _safeString(data['distance']), hasDelivery: _safeBool(data['hasDelivery']),
      phone: _safeString(data['phone']), stock: Map.unmodifiable(stock),
      categories: _safeList(data['categories']), isOpen: _safeBool(data['isOpen']),
      isVerified: _safeBool(data['isVerified']),
      imageUrl: _safeNullableString(data['imageUrl']), ownerId: _safeNullableString(data['ownerId']),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name, 'area': area, 'rating': rating, 'distance': distance,
    'hasDelivery': hasDelivery, 'phone': phone, 'stock': stock,
    'categories': categories, 'isOpen': isOpen, 'isVerified': isVerified, 'imageUrl': imageUrl, 'ownerId': ownerId,
  };
}

class Medicine {
  final String id, name, dose, category, description, icon;
  final double price;
  final double? oldPrice;
  /// Retained for old callers only. Do not derive stock or counts from this.
  final List<String> availableInPharmacies;
  final bool requiresPrescription, isPopular;
  final int? discount;

  const Medicine({
    required this.id, required this.name, required this.dose,
    required this.category, required this.description, required this.price,
    required this.icon, required this.availableInPharmacies,
    this.oldPrice, this.requiresPrescription = false, this.isPopular = false, this.discount,
  });

  MedicineCategory get categoryEnum => MedicineCategory.fromString(category);
  bool get hasValidPrice => price.isFinite && price > 0;
  bool isAvailableIn(Pharmacy pharmacy) => pharmacy.has(id);
  double? get discountPercent => oldPrice != null && oldPrice!.isFinite &&
          oldPrice! > price && price >= 0
      ? ((oldPrice! - price) / oldPrice! * 100).roundToDouble() : null;

  bool matches(String query) => matchesSearch(query, [
    name, dose, category, categoryEnum.label, ...categoryEnum.aliases,
  ]);

  factory Medicine.fromFirestore(DocumentSnapshot doc) =>
      Medicine.fromMap(doc.id, _documentMap(doc));

  factory Medicine.fromMap(String id, Map<String, dynamic> data) => Medicine(
    id: id, name: _safeString(data['name'], 'دواء غير مسمّى'), dose: _safeString(data['dose']),
    category: _safeString(data['category']), description: _safeString(data['description']),
    price: _safeDouble(data['price']) ?? 0, oldPrice: _safeDouble(data['oldPrice']),
    icon: _safeString(data['icon'], '💊'), availableInPharmacies: _safeList(data['availableInPharmacies']),
    // Missing/malformed prescription flags need professional review, not a silent "false".
    requiresPrescription: _safeBool(data['requiresPrescription'], fallback: true),
    isPopular: _safeBool(data['isPopular']),
    discount: data['discount'] == null ? null : _safeInt(data['discount'], 0).clamp(0, 100).toInt(),
  );

  Map<String, dynamic> toMap() => {
    'name': name, 'dose': dose, 'category': category, 'description': description,
    'price': price, 'oldPrice': oldPrice, 'icon': icon,
    'availableInPharmacies': availableInPharmacies,
    'requiresPrescription': requiresPrescription, 'isPopular': isPopular, 'discount': discount,
  };
}

class Reservation {
  final String id, medicineName, pharmacyName, reservedAt;
  final String? pharmacyId, medicineId;
  final ReservationStatus status;
  /// Legacy input retained for compatibility. The UI does not promise automatic expiry.
  final int hoursLeft;
  final int quantity;
  final bool isDelivery, stockDeducted, requiresPrescription, prescriptionVerified, quantityRecorded;
  /// Total price and unit price, both snapshotted from the catalogue at reservation time.
  final double? price, unitPrice;
  final String? userId, userName, userPhone, medicineIcon;

  const Reservation({
    required this.id, required this.medicineName, required this.pharmacyName,
    required this.reservedAt, required this.status, this.hoursLeft = 24,
    this.pharmacyId, this.medicineId, this.quantity = 1, this.isDelivery = false,
    this.price, this.unitPrice, this.userId, this.userName, this.userPhone, this.medicineIcon,
    this.stockDeducted = false, this.requiresPrescription = false, this.prescriptionVerified = false, this.quantityRecorded = true,
  });

  DateTime? get createdAt => DateTime.tryParse(reservedAt);

  factory Reservation.fromFirestore(DocumentSnapshot doc) =>
      Reservation.fromMap(doc.id, _documentMap(doc));

  factory Reservation.fromMap(String id, Map<String, dynamic> data) {
    final created = _safeDate(data['createdAt']) ?? _safeDate(data['reservedAt']);
    return Reservation(
      id: id, medicineName: _safeString(data['medicineName'], 'دواء غير معروف'),
      pharmacyName: _safeString(data['pharmacyName'], 'صيدلية غير معروفة'),
      pharmacyId: _safeNullableString(data['pharmacyId']), medicineId: _safeNullableString(data['medicineId']),
      reservedAt: created?.toIso8601String() ?? '', status: parseReservationStatus(data['status']),
      hoursLeft: _safeInt(data['hoursLeft'], 24), quantity: _safeInt(data['quantity'], 1),
      quantityRecorded: data.containsKey('quantity') && _safeInt(data['quantity'], 0) > 0,
      isDelivery: _safeBool(data['isDelivery']), price: _safeDouble(data['price']), unitPrice: _safeDouble(data['unitPrice']),
      userId: _safeNullableString(data['userId']), userName: _safeNullableString(data['userName']),
      userPhone: _safeNullableString(data['userPhone']), medicineIcon: _safeString(data['medicineIcon'], '💊'),
      stockDeducted: _safeBool(data['stockDeducted']),
      requiresPrescription: _safeBool(data['requiresPrescription'], fallback: true),
      prescriptionVerified: _safeBool(data['prescriptionVerified']),
    );
  }

  Map<String, dynamic> toMap() => {
    'medicineName': medicineName, 'pharmacyName': pharmacyName,
    'pharmacyId': pharmacyId, 'medicineId': medicineId, 'reservedAt': reservedAt,
    'status': status.name, 'hoursLeft': hoursLeft, 'quantity': quantity,
    'isDelivery': isDelivery, 'price': price, 'unitPrice': unitPrice,
    'userId': userId, 'userName': userName, 'userPhone': userPhone, 'medicineIcon': medicineIcon,
    'stockDeducted': stockDeducted, 'requiresPrescription': requiresPrescription,
    'prescriptionVerified': prescriptionVerified,
  };
}

class PharmacyReview {
  final String id, userName, comment;
  final int rating;
  final DateTime? createdAt;
  const PharmacyReview({required this.id, required this.userName, required this.comment,
    required this.rating, this.createdAt});

  factory PharmacyReview.fromFirestore(DocumentSnapshot doc) {
    final data = _documentMap(doc);
    return PharmacyReview(id: doc.id, userName: _safeString(data['userName'], 'مستخدم'),
      comment: _safeString(data['comment']), rating: _safeInt(data['rating'], 0).clamp(0, 5).toInt(),
      createdAt: _safeDate(data['updatedAt']) ?? _safeDate(data['createdAt']));
  }
}

Map<String, dynamic> _documentMap(DocumentSnapshot doc) {
  final data = doc.data();
  return data is Map<String, dynamic> ? data : <String, dynamic>{};
}

String _safeString(Object? value, [String fallback = '']) =>
    value is String && value.trim().isNotEmpty ? value.trim() : fallback;

String? _safeNullableString(Object? value) {
  final text = _safeString(value);
  return text.isEmpty ? null : text;
}

List<String> _safeList(Object? value) => value is Iterable
    ? List<String>.unmodifiable(value.whereType<String>().where((item) => item.trim().isNotEmpty))
    : const [];

int _safeInt(Object? value, int fallback) {
  if (value is int) return value;
  if (value is num && value.isFinite && value == value.truncateToDouble()) return value.toInt();
  if (value is String) return int.tryParse(normalizeDigits(value.trim())) ?? fallback;
  return fallback;
}

double? _safeDouble(Object? value) {
  final number = value is num ? value.toDouble()
      : value is String ? double.tryParse(normalizeDigits(value.trim())) : null;
  return number != null && number.isFinite ? number : null;
}

bool _safeBool(Object? value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is String) {
    if (value.toLowerCase() == 'true') return true;
    if (value.toLowerCase() == 'false') return false;
  }
  return fallback;
}

DateTime? _safeDate(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return value is String ? DateTime.tryParse(value) : null;
}
