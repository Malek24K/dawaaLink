import 'models.dart';

/// Production seeding is deliberately unavailable from the application.
/// Use reviewed fixtures in the Firebase Emulator, never an end-user Settings action.
class SeedData {
  SeedData._();
  static const List<Medicine> medicines = [];
  static const List<Pharmacy> pharmacies = [];
  static const List<String> categories = [];
  @Deprecated('Prepare reviewed emulator fixtures outside the client application.')
  static Future<void> uploadAll() async => throw UnsupportedError(
    'Client-side production seeding is disabled. See docs/MIGRATION.md.');
}
