import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'core/errors.dart';
import 'core/search_utils.dart';
import 'core/validation.dart';
import 'models.dart';

/// Client-side correctness checks are NOT an authorization boundary.
/// Deploy compatible, emulator-tested Security Rules or move privileged writes
/// into trusted callable functions before releasing. See docs/SECURITY.md.
class FirebaseService {
  FirebaseService._();
  static FirebaseFirestore? _testFirestore;
  static FirebaseAuth? _testAuth;
  static FirebaseFirestore get _firestore => _testFirestore ?? FirebaseFirestore.instance;
  static FirebaseAuth get _auth => _testAuth ?? FirebaseAuth.instance;

  /// Prevent the auth gate from navigating halfway through account creation.
  static final authOperationInProgress = ValueNotifier<bool>(false);

  @visibleForTesting
  static void configureForTesting({FirebaseFirestore? firestore, FirebaseAuth? auth}) {
    _testFirestore = firestore;
    _testAuth = auth;
  }

  static User? get currentUser => _auth.currentUser;
  static String? get userId => currentUser?.uid;
  static String? get userEmail => currentUser?.email;
  static bool get isLoggedIn => currentUser != null;
  static Stream<User?> authStateChanges() => _auth.authStateChanges();

  static User _requireUser() {
    final user = currentUser;
    if (user == null) throw const AppFailure('sign-in-required', 'سجّل الدخول لإتمام هذه العملية.');
    return user;
  }

  static void _checkId(String? id, String label) {
    if (id == null || id.trim().isEmpty || id.length > 128 || id.contains('/') || id == '.' || id == '..') {
      throw AppFailure('invalid-id', 'معرّف $label غير صالح. أعد فتح الصفحة.');
    }
  }

  static void _checkOwner(Pharmacy pharmacy) {
    if (pharmacy.ownerId != _requireUser().uid) {
      throw const AppFailure('not-owner', 'لا يمكنك تعديل بيانات صيدلية لا تتبع لحسابك.');
    }
  }

  /// Tolerant display parsing must never silently repair corrupt stored stock.
  static Map<String, int> _stockForWrite(DocumentSnapshot<Map<String, dynamic>> doc) {
    final raw = doc.data()?['stock'];
    if (raw == null) return <String, int>{};
    if (raw is! Map) throw const AppFailure('invalid-stock-data', 'بنية المخزون غير صالحة. راجع مسؤول البيانات.');
    final stock = <String, int>{};
    for (final entry in raw.entries) {
      if (entry.key is! String || entry.value is! int || (entry.value as int) < 0 ||
          (entry.value as int) > maxStockQuantity) {
        throw const AppFailure('invalid-stock-data', 'توجد قيم مخزون غير سليمة. يلزم إصلاحها قبل تنفيذ أي تغيير.');
      }
      stock[entry.key as String] = entry.value as int;
    }
    return stock;
  }

  static Future<UserCredential> signInWithEmail({required String email, required String password}) async {
    return _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  static Future<UserCredential> registerWithEmail({required String email, required String password,
    String name = '', String phone = ''}) =>
      registerAccount(email: email, password: password, name: name, phone: phone);

  static Future<UserCredential> registerPharmacistAccount({required String email,
    required String password, required String pharmacyName, required String area,
    required String phone, String name = ''}) => registerAccount(
      email: email, password: password, name: name, phone: phone,
      pharmacyName: pharmacyName, area: area);

  static Future<UserCredential> registerAccount({required String email, required String password,
    required String name, required String phone, String? pharmacyName, String? area}) async {
    if (validateEmail(email) != null || validatePhone(phone) != null || name.trim().isEmpty ||
        name.trim().length > 120 || password.length < 8) {
      throw const AppFailure('invalid-profile', 'تحقق من الاسم والهاتف والبريد وكلمة المرور.');
    }
    if (pharmacyName != null && (requiredText(pharmacyName) != null || requiredText(area) != null)) {
      throw const AppFailure('invalid-pharmacy', 'اسم الصيدلية والمنطقة مطلوبان.');
    }
    if (authOperationInProgress.value) {
      throw const AppFailure('auth-busy', 'هناك عملية تسجيل قيد التنفيذ.');
    }
    authOperationInProgress.value = true;
    User? createdUser;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
      createdUser = credential.user;
      if (createdUser == null) throw const AppFailure('registration-failed', 'تعذّر إنشاء الحساب.');
      await createdUser.updateDisplayName(name.trim());
      final batch = _firestore.batch();
      batch.set(_firestore.collection('users').doc(createdUser.uid), {
        'uid': createdUser.uid, 'name': name.trim(), 'email': email.trim(),
        'phone': normalizeDigits(phone.trim()),
        // Enrollment/navigation metadata only. Never authorize writes from this flag.
        'isPharmacist': pharmacyName != null,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (pharmacyName != null) {
        final pharmacy = Pharmacy(id: createdUser.uid, name: pharmacyName.trim(), area: area!.trim(),
            rating: 0, distance: '', hasDelivery: false, phone: normalizeDigits(phone.trim()),
            stock: const {}, categories: const [], isOpen: false, ownerId: createdUser.uid);
        batch.set(_firestore.collection('pharmacies').doc(createdUser.uid), {
          ...pharmacy.toMap(), 'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      return credential;
    } catch (_) {
      // Auth and Firestore cannot share a transaction. Compensate explicitly.
      if (createdUser != null) {
        try {
          await createdUser.delete();
        } catch (_) {
          await _auth.signOut();
          throw const AppFailure('registration-incomplete',
              'لم يكتمل إنشاء الملف، وقد بقي حساب البريد مسجّلاً. استخدم استعادة كلمة المرور ثم تواصل مع مسؤول الخدمة.');
        }
      }
      rethrow;
    } finally {
      authOperationInProgress.value = false;
    }
  }

  static Future<void> resetPassword(String email) async {
    if (validateEmail(email) != null) throw const AppFailure('invalid-email', 'أدخل بريداً إلكترونياً صالحاً.');
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  static Future<void> signOut() => _auth.signOut();

  static Future<Map<String, dynamic>> getUserProfile() async {
    final uid = _requireUser().uid;
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.data() ?? <String, dynamic>{};
  }

  static Stream<Map<String, dynamic>> watchUserProfile() {
    final uid = _requireUser().uid;
    return _firestore.collection('users').doc(uid).snapshots().map((doc) => doc.data() ?? <String, dynamic>{});
  }

  static Future<void> updateUserProfile({required String name, required String phone}) async {
    final user = _requireUser();
    if (requiredText(name, label: 'الاسم') != null || validatePhone(phone) != null) {
      throw const AppFailure('invalid-profile', 'تحقق من الاسم ورقم الهاتف.');
    }
    await _firestore.collection('users').doc(user.uid).set({
      'name': name.trim(), 'phone': normalizeDigits(phone.trim()), 'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<String?> getCurrentPharmacistPharmacyId() async {
    final uid = _requireUser().uid;
    final query = await _firestore.collection('pharmacies').where('ownerId', isEqualTo: uid).limit(2).get();
    if (query.docs.length > 1) throw const AppFailure('multiple-pharmacies',
        'الحساب مرتبط بأكثر من صيدلية. يلزم تحديد الصيدلية المعتمدة مع المسؤول قبل المتابعة.');
    return query.docs.isEmpty ? null : query.docs.first.id;
  }

  static Stream<List<Medicine>> getMedicines() => _firestore.collection('medicines').snapshots()
      .map((snapshot) => snapshot.docs.map(Medicine.fromFirestore).toList());

  static Stream<Medicine?> watchMedicine(String medicineId) {
    _checkId(medicineId, 'الدواء');
    return _firestore.collection('medicines').doc(medicineId).snapshots()
        .map((doc) => doc.exists ? Medicine.fromFirestore(doc) : null);
  }

  static Stream<List<Pharmacy>> getPharmacies() => _firestore.collection('pharmacies').snapshots()
      .map((snapshot) => snapshot.docs.map(Pharmacy.fromFirestore).toList());

  static Stream<Pharmacy?> getPharmacistPharmacy(String pharmacyId) {
    _checkId(pharmacyId, 'الصيدلية');
    return _firestore.collection('pharmacies').doc(pharmacyId).snapshots()
        .map((doc) => doc.exists ? Pharmacy.fromFirestore(doc) : null);
  }

  static Future<void> updatePharmacyStatus(String pharmacyId, {bool? isOpen, bool? hasDelivery}) async {
    _requireUser();
    _checkId(pharmacyId, 'الصيدلية');
    final ref = _firestore.collection('pharmacies').doc(pharmacyId);
    await _firestore.runTransaction<void>((transaction) async {
      final doc = await transaction.get(ref);
      if (!doc.exists) throw const AppFailure('not-found', 'الصيدلية غير موجودة.');
      final pharmacy = Pharmacy.fromFirestore(doc);
      _checkOwner(pharmacy);
      final changes = <String, dynamic>{'updatedAt': FieldValue.serverTimestamp()};
      if (isOpen != null) changes['isOpen'] = isOpen;
      if (hasDelivery != null) changes['hasDelivery'] = hasDelivery;
      transaction.update(ref, changes);
    });
  }

  /// Creates a catalogue document and its initial stock atomically.
  /// An existing shared catalogue entry is never silently overwritten.
  static Future<String> addMedicine(Medicine medicine, {required String pharmacyId, int initialQuantity = 0}) async {
    final uid = _requireUser().uid;
    _checkId(pharmacyId, 'الصيدلية');
    if (requiredText(medicine.name, label: 'اسم الدواء') != null || !medicine.hasValidPrice ||
        medicine.price > 1000000000 || medicine.dose.trim().isEmpty || medicine.dose.length > 80 ||
        medicine.description.length > 1000 || initialQuantity < 0 || initialQuantity > maxStockQuantity) {
      throw const AppFailure('invalid-medicine', 'تحقق من اسم الدواء والسعر والكمية.');
    }
    final medRef = medicine.id.isEmpty ? _firestore.collection('medicines').doc()
        : _firestore.collection('medicines').doc(medicine.id);
    _checkId(medRef.id, 'الدواء');
    final pharmacyRef = _firestore.collection('pharmacies').doc(pharmacyId);
    await _firestore.runTransaction<void>((transaction) async {
      final pharmacyDoc = await transaction.get(pharmacyRef);
      final medicineDoc = await transaction.get(medRef);
      if (!pharmacyDoc.exists) throw const AppFailure('not-found', 'الصيدلية غير موجودة.');
      final pharmacy = Pharmacy.fromFirestore(pharmacyDoc);
      _checkOwner(pharmacy);
      if (medicineDoc.exists) throw const AppFailure('already-exists', 'الدواء موجود بالفعل. حدّث مخزونه بدلاً من إنشاء نسخة.');
      final stock = _stockForWrite(pharmacyDoc)..[medRef.id] = initialQuantity;
      final categories = <String>{...pharmacy.categories, medicine.categoryEnum.label}.toList();
      transaction.set(medRef, {...medicine.toMap(), 'availableInPharmacies': <String>[],
        'createdBy': uid, 'createdAt': FieldValue.serverTimestamp()});
      transaction.update(pharmacyRef, {'stock': stock, 'categories': categories,
        'updatedAt': FieldValue.serverTimestamp()});
    });
    return medRef.id;
  }

  /// Compare-and-set prevents a stale inventory form from overwriting a booking.
  static Future<void> setMedicineStock({required String pharmacyId, required String medicineId,
    required int quantity, required int expectedQuantity}) async {
    _requireUser();
    _checkId(pharmacyId, 'الصيدلية');
    _checkId(medicineId, 'الدواء');
    if (quantity < 0 || quantity > maxStockQuantity) throw const AppFailure('invalid-stock', 'أدخل كمية صحيحة غير سالبة.');
    final pharmacyRef = _firestore.collection('pharmacies').doc(pharmacyId);
    final medRef = _firestore.collection('medicines').doc(medicineId);
    await _firestore.runTransaction<void>((transaction) async {
      final pharmacyDoc = await transaction.get(pharmacyRef);
      final medDoc = await transaction.get(medRef);
      if (!pharmacyDoc.exists || !medDoc.exists) throw const AppFailure('not-found', 'الصيدلية أو الدواء غير موجود.');
      final pharmacy = Pharmacy.fromFirestore(pharmacyDoc);
      _checkOwner(pharmacy);
      if (pharmacy.qty(medicineId) != expectedQuantity) {
        throw const AppFailure('stock-changed', 'تغيّر المخزون أثناء التعديل. أغلق النافذة وافتحها مجدداً قبل الحفظ.');
      }
      final stock = _stockForWrite(pharmacyDoc)..[medicineId] = quantity;
      final categories = <String>{...pharmacy.categories, Medicine.fromFirestore(medDoc).categoryEnum.label}.toList();
      transaction.update(pharmacyRef, {'stock': stock, 'categories': categories, 'updatedAt': FieldValue.serverTimestamp()});
    });
  }

  /// Stable ID per confirmation attempt. Reuse it for a network retry.
  static String newReservationId() => _firestore.collection('reservations').doc().id;

  static Future<String> addReservation(Reservation request) async {
    final user = _requireUser();
    _checkId(request.pharmacyId, 'الصيدلية');
    _checkId(request.medicineId, 'الدواء');
    if (request.quantity < 1 || request.quantity > maxReservationQuantity) {
      throw const AppFailure('invalid-quantity', 'اختر كمية بين 1 و99.');
    }
    if (request.isDelivery) {
      throw const AppFailure('delivery-unavailable', 'الحجز داخل التطبيق للاستلام من الصيدلية فقط. نسّق التوصيل معها هاتفياً.');
    }
    final reservationRef = request.id.isEmpty ? _firestore.collection('reservations').doc()
        : _firestore.collection('reservations').doc(request.id);
    _checkId(reservationRef.id, 'الحجز');
    final pharmacyRef = _firestore.collection('pharmacies').doc(request.pharmacyId!);
    final medicineRef = _firestore.collection('medicines').doc(request.medicineId!);
    final profileRef = _firestore.collection('users').doc(user.uid);

    return _firestore.runTransaction<String>((transaction) async {
      final existingDoc = await transaction.get(reservationRef);
      if (existingDoc.exists) {
        final existing = Reservation.fromFirestore(existingDoc);
        if (existing.userId != user.uid || existing.medicineId != request.medicineId ||
            existing.pharmacyId != request.pharmacyId || existing.quantity != request.quantity ||
            existing.isDelivery != request.isDelivery) {
          throw const AppFailure('duplicate-request', 'تغيّرت تفاصيل المحاولة السابقة. افتح حجزاً جديداً.');
        }
        if (!existing.status.isActive) {
          throw const AppFailure('request-already-resolved', 'هذه المحاولة تخص حجزاً انتهى. راجع «حجوزاتي» قبل إنشاء حجز جديد.');
        }
        return existingDoc.id;
      }
      // All transaction reads precede any writes.
      final pharmacyDoc = await transaction.get(pharmacyRef);
      final medicineDoc = await transaction.get(medicineRef);
      final profileDoc = await transaction.get(profileRef);
      if (!pharmacyDoc.exists || !medicineDoc.exists) throw const AppFailure('not-found', 'الصيدلية أو الدواء لم يعد متاحاً.');
      final pharmacy = Pharmacy.fromFirestore(pharmacyDoc);
      final medicine = Medicine.fromFirestore(medicineDoc);
      if (!pharmacy.isOpen) throw const AppFailure('pharmacy-closed', 'الصيدلية مغلقة حالياً. اختر صيدلية أخرى.');
      if (!medicine.hasValidPrice || medicine.price > 1000000000) throw const AppFailure('invalid-price', 'سعر الدواء يحتاج تحديثاً من الصيدلية.');
      if (!pharmacy.stock.containsKey(medicine.id) && pharmacy.stock.containsKey(medicine.name)) {
        throw const AppFailure('legacy-stock', 'يحتاج مخزون هذا الدواء إلى تحديث المعرّفات لدى الصيدلية قبل الحجز.');
      }
      if (pharmacy.qty(medicine.id) < request.quantity) throw const AppFailure('insufficient-stock', 'الكمية المطلوبة لم تعد متاحة. راجع المخزون الحالي.');
      final quote = request.unitPrice ?? (request.price == null ? null : request.price! / request.quantity);
      if (quote == null || !quote.isFinite || (quote - medicine.price).abs() > 0.001) {
        throw const AppFailure('price-changed', 'تغيّر السعر. راجع السعر المحدّث ثم أكّد الحجز مجدداً.');
      }
      final profile = profileDoc.data() ?? <String, dynamic>{};
      final phone = profile['phone'] is String ? profile['phone'] as String : (user.phoneNumber ?? '');
      if (validatePhone(phone) != null) throw const AppFailure('phone-required', 'أضف رقم هاتف صحيحاً من صفحة حسابي قبل الحجز.');
      final name = profile['name'] is String ? profile['name'] as String : (user.displayName ?? 'مستخدم');
      final stock = _stockForWrite(pharmacyDoc)..[medicine.id] = pharmacy.qty(medicine.id) - request.quantity;
      final reservation = Reservation(id: reservationRef.id, medicineName: medicine.name,
          pharmacyName: pharmacy.name, pharmacyId: pharmacy.id, medicineId: medicine.id,
          reservedAt: DateTime.now().toUtc().toIso8601String(), status: ReservationStatus.reserved,
          quantity: request.quantity, price: medicine.price * request.quantity, unitPrice: medicine.price,
          userId: user.uid, userName: name, userPhone: normalizeDigits(phone), medicineIcon: medicine.icon,
          stockDeducted: true, requiresPrescription: medicine.requiresPrescription);
      transaction.update(pharmacyRef, {'stock': stock, 'updatedAt': FieldValue.serverTimestamp()});
      transaction.set(reservationRef, {...reservation.toMap(),
        'createdAt': FieldValue.serverTimestamp(), 'updatedAt': FieldValue.serverTimestamp(), 'schemaVersion': 2});
      return reservationRef.id;
    });
  }

  static Stream<List<Reservation>> getUserReservations() {
    final uid = _requireUser().uid;
    return _firestore.collection('reservations').where('userId', isEqualTo: uid).snapshots().map(_sortedReservations);
  }

  static Stream<List<Reservation>> getPharmacyOrders(String pharmacyId) {
    _checkId(pharmacyId, 'الصيدلية');
    return _firestore.collection('reservations').where('pharmacyId', isEqualTo: pharmacyId).snapshots().map(_sortedReservations);
  }

  static List<Reservation> _sortedReservations(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final rows = snapshot.docs.map(Reservation.fromFirestore).toList();
    rows.sort((a, b) => (b.createdAt ?? DateTime(1970)).compareTo(a.createdAt ?? DateTime(1970)));
    return rows;
  }

  static Future<void> cancelReservation(String reservationId) =>
      _changeReservationStatus(reservationId, ReservationStatus.cancelled, customerCancellation: true);

  static Future<void> updateReservationStatus(String reservationId, ReservationStatus status,
      {bool prescriptionVerified = false}) => _changeReservationStatus(reservationId, status,
      prescriptionVerified: prescriptionVerified);

  static Future<void> _changeReservationStatus(String reservationId, ReservationStatus next,
      {bool customerCancellation = false, bool prescriptionVerified = false}) async {
    final uid = _requireUser().uid;
    _checkId(reservationId, 'الحجز');
    final ref = _firestore.collection('reservations').doc(reservationId);
    await _firestore.runTransaction<void>((transaction) async {
      final doc = await transaction.get(ref);
      if (!doc.exists) throw const AppFailure('not-found', 'الحجز غير موجود.');
      final order = Reservation.fromFirestore(doc);
      if (customerCancellation && order.userId != uid) throw const AppFailure('not-owner', 'لا يمكنك إلغاء حجز مستخدم آخر.');
      _checkId(order.pharmacyId, 'الصيدلية');
      final pharmacyRef = _firestore.collection('pharmacies').doc(order.pharmacyId!);
      final pharmacyDoc = await transaction.get(pharmacyRef);
      if (!customerCancellation && (!pharmacyDoc.exists || Pharmacy.fromFirestore(pharmacyDoc).ownerId != uid)) {
        throw const AppFailure('not-owner', 'لا يمكنك تعديل طلبات هذه الصيدلية.');
      }
      if (!customerCancellation && next == ReservationStatus.cancelled) {
        throw const AppFailure('invalid-status', 'استخدم الاعتذار عن الطلب بدلاً من إلغاء حجز الزبون.');
      }
      if (order.status == next && next != ReservationStatus.unknown) return;
      if (!order.status.canTransitionTo(next) || (customerCancellation && !order.status.canCancel)) {
        throw const AppFailure('invalid-transition', 'تغيّرت حالة الطلب ولم تعد هذه العملية متاحة.');
      }
      if (next == ReservationStatus.delivered && order.requiresPrescription &&
          !order.prescriptionVerified && !prescriptionVerified) {
        throw const AppFailure('prescription-required', 'يجب أن يؤكد الصيدلي التحقق من الوصفة قبل تسجيل الاستلام.');
      }
      final restoreStock = (next == ReservationStatus.cancelled || next == ReservationStatus.rejected) && order.stockDeducted;
      if (restoreStock) {
        if (!pharmacyDoc.exists || order.medicineId == null || !order.quantityRecorded || order.quantity < 1 || order.quantity > maxReservationQuantity) {
          throw const AppFailure('repair-required', 'بيانات المخزون تحتاج مراجعة المسؤول قبل إلغاء هذا الطلب.');
        }
        final pharmacy = Pharmacy.fromFirestore(pharmacyDoc);
        final restored = pharmacy.qty(order.medicineId!) + order.quantity;
        if (restored > maxStockQuantity) throw const AppFailure('repair-required', 'تعذّرت إعادة المخزون؛ راجع المسؤول.');
        final stock = _stockForWrite(pharmacyDoc)..[order.medicineId!] = restored;
        transaction.update(pharmacyRef, {'stock': stock, 'updatedAt': FieldValue.serverTimestamp()});
      }
      final updates = <String, dynamic>{'status': next.name,
        'updatedAt': FieldValue.serverTimestamp(), 'updatedBy': uid};
      if (restoreStock) updates['stockDeducted'] = false;
      if (next == ReservationStatus.cancelled) updates['cancelledAt'] = FieldValue.serverTimestamp();
      if (prescriptionVerified && next == ReservationStatus.delivered) {
        updates.addAll({'prescriptionVerified': true, 'prescriptionVerifiedBy': uid,
          'prescriptionVerifiedAt': FieldValue.serverTimestamp()});
      }
      transaction.update(ref, updates);
    });
  }

  static Stream<List<PharmacyReview>> getReviews(String pharmacyId) {
    _checkId(pharmacyId, 'الصيدلية');
    return _firestore.collection('pharmacies').doc(pharmacyId).collection('reviews').snapshots().map((snapshot) {
      final reviews = snapshot.docs.map(PharmacyReview.fromFirestore).where((review) => review.rating >= 1).toList();
      reviews.sort((a, b) => (b.createdAt ?? DateTime(1970)).compareTo(a.createdAt ?? DateTime(1970)));
      return reviews;
    });
  }

  /// One review per user and pharmacy, backed by a delivered reservation.
  /// Security Rules must independently validate reservationId and author UID.
  static Future<void> submitReview({required String pharmacyId, required int rating, required String comment}) async {
    final user = _requireUser();
    _checkId(pharmacyId, 'الصيدلية');
    if (rating < 1 || rating > 5 || comment.trim().length > 500) {
      throw const AppFailure('invalid-review', 'اختر من 1 إلى 5 نجوم، وتعليقاً لا يتجاوز 500 حرف.');
    }
    final eligible = await _firestore.collection('reservations').where('userId', isEqualTo: user.uid)
        .where('pharmacyId', isEqualTo: pharmacyId).where('status', isEqualTo: 'delivered').limit(1).get();
    if (eligible.docs.isEmpty) throw const AppFailure('review-not-eligible', 'يمكنك تقييم الصيدلية بعد استلام طلب منها.');
    final pharmacyRef = _firestore.collection('pharmacies').doc(pharmacyId);
    final reviewRef = pharmacyRef.collection('reviews').doc(user.uid);
    await _firestore.runTransaction<void>((transaction) async {
      final orderDoc = await transaction.get(eligible.docs.first.reference);
      final pharmacyDoc = await transaction.get(pharmacyRef);
      final oldReview = await transaction.get(reviewRef);
      final profileDoc = await transaction.get(_firestore.collection('users').doc(user.uid));
      if (!pharmacyDoc.exists || !orderDoc.exists) throw const AppFailure('not-found', 'تعذّر التحقق من بيانات التقييم.');
      final order = Reservation.fromFirestore(orderDoc);
      if (order.userId != user.uid || order.pharmacyId != pharmacyId || order.status != ReservationStatus.delivered ||
          Pharmacy.fromFirestore(pharmacyDoc).ownerId == user.uid) {
        throw const AppFailure('review-not-eligible', 'هذا الحساب غير مؤهل لتقييم الصيدلية.');
      }
      final profileName = profileDoc.data()?['name'];
      transaction.set(reviewRef, {'userId': user.uid, 'userName': profileName is String && profileName.trim().isNotEmpty
          ? profileName.trim() : (user.displayName ?? 'مستخدم'),
        'rating': rating, 'comment': comment.trim(), 'reservationId': order.id,
        'createdAt': oldReview.data()?['createdAt'] ?? FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp()});
    });
  }
}