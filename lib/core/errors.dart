import 'package:firebase_core/firebase_core.dart';

/// A safe, user-facing message. Do not expose raw Firebase errors or user data.
class AppFailure implements Exception {
  final String code;
  final String message;
  const AppFailure(this.code, this.message);

  @override
  String toString() => message;
}

String friendlyError(Object? error) {
  if (error is AppFailure) return error.message;
  if (error is FirebaseException) {
    switch (error.code) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'تعذّر تسجيل الدخول. تحقق من البريد الإلكتروني وكلمة المرور.';
      case 'email-already-in-use':
        return 'هذا البريد مستخدم. سجّل الدخول أو استعد كلمة المرور.';
      case 'invalid-email':
        return 'أدخل بريداً إلكترونياً صالحاً.';
      case 'weak-password':
        return 'كلمة المرور لا تستوفي متطلبات الأمان.';
      case 'network-request-failed':
      case 'unavailable':
      case 'deadline-exceeded':
        return 'تعذّر الاتصال بالخدمة. تحقق من الإنترنت ثم أعد المحاولة.';
      case 'permission-denied':
        return 'لا تملك صلاحية هذه العملية، أو أن إعدادات الوصول تحتاج مراجعة.';
      case 'unauthenticated':
      case 'user-token-expired':
        return 'انتهت صلاحية الجلسة. سجّل الدخول مجدداً.';
      case 'too-many-requests':
      case 'resource-exhausted':
        return 'هناك محاولات كثيرة حالياً. حاول مرة أخرى لاحقاً.';
      case 'user-disabled':
        return 'هذا الحساب غير متاح. تواصل مع مسؤول الخدمة.';
      case 'failed-precondition':
        return 'الخدمة تحتاج استكمال إعداداتها. تواصل مع مسؤول التطبيق.';
      case 'aborted':
        return 'تغيّرت البيانات أثناء تنفيذ الطلب. أعد المحاولة.';
    }
  }
  return 'تعذّر إتمام العملية. حاول مرة أخرى.';
}
