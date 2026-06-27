// ============================================================
//  DawaaLink — داواء لينك
//  Flutter UI Prototype (Mock Data Only — No Backend)
//  Author: Generated for DawaaLink Aleppo Healthcare Project
//  Modes: Raw (Initial) vs Advanced (Bee Order–style)
//  Age Layouts: Youth (<50) vs Elderly (>50)
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const DawaaLinkApp());
}

// ─────────────────────────────────────────────
//  APP ENTRY
// ─────────────────────────────────────────────
class DawaaLinkApp extends StatefulWidget {
  const DawaaLinkApp({super.key});

  @override
  State<DawaaLinkApp> createState() => _DawaaLinkAppState();
}

class _DawaaLinkAppState extends State<DawaaLinkApp> {
  // Global app state
  AppMode appMode = AppMode.raw;
  int userAge = 28;

  void setMode(AppMode mode) => setState(() => appMode = mode);
  void setAge(int age) => setState(() => userAge = age);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'داواء لينك',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: const Locale('ar'),
      home: SplashScreen(
        onModeSelected: (mode, age) {
          setMode(mode);
          setAge(age);
        },
        appMode: appMode,
        userAge: userAge,
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  ENUMS & CONSTANTS
// ─────────────────────────────────────────────
enum AppMode { raw, advanced }

class AppColors {
  static const primary = Color(0xFF1DB954);     // vibrant green
  static const primaryDark = Color(0xFF158A3E);
  static const secondary = Color(0xFFFF8C00);   // orange for delivery
  static const surface = Color(0xFFF7F9FC);
  static const card = Colors.white;
  static const textPrimary = Color(0xFF0D1B2A);
  static const textSecondary = Color(0xFF6B7280);
  static const elderlyAccent = Color(0xFF2563EB); // bigger, calmer blue
  static const star = Color(0xFFFFC107);
  static const tagBg = Color(0xFFE8F5E9);
  static const tagText = Color(0xFF1DB954);
}

class AppTheme {
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    fontFamily: 'sans-serif',
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
    scaffoldBackgroundColor: AppColors.surface,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.zero,
    ),
  );
}

// ─────────────────────────────────────────────
//  MOCK DATA MODELS
// ─────────────────────────────────────────────
class Pharmacy {
  final String name;
  final String area;
  final double rating;
  final String distance;
  final bool hasDelivery;
  final String phone;
  final List<String> availableMeds;

  const Pharmacy({
    required this.name,
    required this.area,
    required this.rating,
    required this.distance,
    required this.hasDelivery,
    required this.phone,
    required this.availableMeds,
  });
}

class Medicine {
  final String name;
  final String dose;
  final String category;
  final String description;
  final int stock;
  final String icon;

  const Medicine({
    required this.name,
    required this.dose,
    required this.category,
    required this.description,
    required this.stock,
    required this.icon,
  });
}

class Reservation {
  final String medicineName;
  final String pharmacyName;
  final String reservedAt;
  ReservationStatus status;
  final int hoursLeft;

  Reservation({
    required this.medicineName,
    required this.pharmacyName,
    required this.reservedAt,
    required this.status,
    required this.hoursLeft,
  });
}

enum ReservationStatus { reserved, preparing, ready, delivered }

// ─────────────────────────────────────────────
//  MOCK DATA
// ─────────────────────────────────────────────
class MockData {
  static const List<Pharmacy> pharmacies = [
    Pharmacy(
      name: 'صيدلية النور',
      area: 'الفرقان',
      rating: 4.9,
      distance: '200 متر',
      hasDelivery: true,
      phone: '0933123456',
      availableMeds: ['أملوديبين 5 مجم', 'ميتفورمين 500 مجم', 'أتورفاستاتين'],
    ),
    Pharmacy(
      name: 'صيدلية الأمل',
      area: 'السبيل',
      rating: 4.7,
      distance: '450 متر',
      hasDelivery: true,
      phone: '0944987654',
      availableMeds: ['أملوديبين 5 مجم', 'إنسولين جلارجين', 'أسبيرين 100'],
    ),
    Pharmacy(
      name: 'صيدلية الشفاء',
      area: 'الحمدانية',
      rating: 4.5,
      distance: '1.2 كم',
      hasDelivery: false,
      phone: '0966112233',
      availableMeds: ['ميتفورمين 500 مجم', 'ليزينوبريل 10 مجم'],
    ),
    Pharmacy(
      name: 'صيدلية الهلال',
      area: 'الجميلية',
      rating: 4.8,
      distance: '800 متر',
      hasDelivery: true,
      phone: '0911445566',
      availableMeds: ['أملوديبين 5 مجم', 'وارفارين 5 مجم', 'كلوبيدوغريل'],
    ),
  ];

  static const List<Medicine> medicines = [
    Medicine(
      name: 'أملوديبين 5 مجم',
      dose: '5 مجم',
      category: 'أدوية ضغط',
      description:
      'يستخدم لعلاج ارتفاع ضغط الدم والذبحة الصدرية. يساعد على ارتخاء الأوعية الدموية.',
      stock: 3,
      icon: '💊',
    ),
    Medicine(
      name: 'ميتفورمين 500 مجم',
      dose: '500 مجم',
      category: 'أدوية سكري',
      description:
      'دواء خافض لسكر الدم يستخدم لعلاج مرض السكري من النوع الثاني.',
      stock: 5,
      icon: '💉',
    ),
    Medicine(
      name: 'أتورفاستاتين 20 مجم',
      dose: '20 مجم',
      category: 'أدوية قلب',
      description: 'يستخدم لخفض مستوى الكوليسترول في الدم والوقاية من أمراض القلب.',
      stock: 2,
      icon: '🫀',
    ),
    Medicine(
      name: 'إنسولين جلارجين',
      dose: '100 وحدة/مل',
      category: 'أدوية سكري',
      description: 'إنسولين طويل المفعول يستخدم للتحكم في مستوى السكر في الدم.',
      stock: 1,
      icon: '💉',
    ),
    Medicine(
      name: 'وارفارين 5 مجم',
      dose: '5 مجم',
      category: 'أدوية نادرة',
      description: 'مضاد للتخثر يستخدم لمنع تكوين الجلطات الدموية.',
      stock: 4,
      icon: '🩸',
    ),
    Medicine(
      name: 'جهاز قياس السكر',
      dose: '-',
      category: 'مستلزمات طبية',
      description: 'جهاز دقيق لقياس مستوى الغلوكوز في الدم بسهولة.',
      stock: 6,
      icon: '🩺',
    ),
  ];

  static List<Reservation> get reservations => [
    Reservation(
      medicineName: 'أملوديبين 5 مجم',
      pharmacyName: 'صيدلية النور - الفرقان',
      reservedAt: 'اليوم الساعة 10:30 ص',
      status: ReservationStatus.preparing,
      hoursLeft: 8,
    ),
    Reservation(
      medicineName: 'ميتفورمين 500 مجم',
      pharmacyName: 'صيدلية الأمل - السبيل',
      reservedAt: 'أمس الساعة 3:00 م',
      status: ReservationStatus.ready,
      hoursLeft: 2,
    ),
  ];

  static const List<String> categories = [
    'أدوية سكري',
    'أدوية ضغط',
    'أدوية قلب',
    'أدوية نادرة',
    'مستلزمات طبية',
  ];
}

// ─────────────────────────────────────────────
//  SPLASH / MODE SELECTOR
// ─────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  final Function(AppMode, int) onModeSelected;
  final AppMode appMode;
  final int userAge;

  const SplashScreen({
    super.key,
    required this.onModeSelected,
    required this.appMode,
    required this.userAge,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  bool _showConfig = false;
  int _selectedAge = 28;
  AppMode _selectedMode = AppMode.advanced;

  @override
  void initState() {
    super.initState();
    _selectedAge = widget.userAge;
    _selectedMode = widget.appMode;
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showConfig = true);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _launch() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => _selectedMode == AppMode.raw
            ? RawModeShell(userAge: _selectedAge)
            : AdvancedModeShell(userAge: _selectedAge),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: FadeTransition(
        opacity: _fade,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 20),
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(.15),
                            blurRadius: 20,
                            offset: const Offset(0, 8))
                      ],
                    ),
                    child: const Center(
                      child: Text('💊', style: TextStyle(fontSize: 44)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'داواء لينك',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'احجز دواءك من أقرب صيدلية',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 40),
                  if (_showConfig) ...[
                    _ConfigCard(
                      selectedMode: _selectedMode,
                      selectedAge: _selectedAge,
                      onModeChanged: (m) => setState(() => _selectedMode = m),
                      onAgeChanged: (a) => setState(() => _selectedAge = a),
                      onLaunch: _launch,
                    ),
                  ] else ...[
                    const CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfigCard extends StatelessWidget {
  final AppMode selectedMode;
  final int selectedAge;
  final ValueChanged<AppMode> onModeChanged;
  final ValueChanged<int> onAgeChanged;
  final VoidCallback onLaunch;

  const _ConfigCard({
    required this.selectedMode,
    required this.selectedAge,
    required this.onModeChanged,
    required this.onAgeChanged,
    required this.onLaunch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(.12),
              blurRadius: 30,
              offset: const Offset(0, 10))
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '⚙️  ضبط النموذج',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Mode selector
          const Text('نوع العرض:',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  fontSize: 13)),
          const SizedBox(height: 10),
          _ModeToggle(selected: selectedMode, onChanged: onModeChanged),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),

          // Age group
          const Text('الفئة العمرية:',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  fontSize: 13)),
          const SizedBox(height: 10),
          if (selectedMode == AppMode.advanced) ...[
            _AgeToggle(selectedAge: selectedAge, onChanged: onAgeChanged),
          ] else ...[
            Container(
              padding:
              const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12)),
              child: const Text(
                'النمط الأولي لا يتضمن تكيّف عمري',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
          ],

          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: onLaunch,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              textStyle: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800),
            ),
            child: const Text('ابدأ التجربة '),
          ),
        ],
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  final AppMode selected;
  final ValueChanged<AppMode> onChanged;
  const _ModeToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ToggleBtn(
            label: '🔴  النمط الأولي',
            sublabel: 'قبل',
            active: selected == AppMode.raw,
            onTap: () => onChanged(AppMode.raw),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ToggleBtn(
            label: '🟢  النمط المتقدم',
            sublabel: 'بعد',
            active: selected == AppMode.advanced,
            onTap: () => onChanged(AppMode.advanced),
          ),
        ),
      ],
    );
  }
}

class _AgeToggle extends StatelessWidget {
  final int selectedAge;
  final ValueChanged<int> onChanged;
  const _AgeToggle({required this.selectedAge, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isYouth = selectedAge < 50;
    return Row(
      children: [
        Expanded(
          child: _ToggleBtn(
            label: '👤  أقل من 50',
            sublabel: 'واجهة شبابية',
            active: isYouth,
            onTap: () => onChanged(28),
            activeColor: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ToggleBtn(
            label: '👴  أكثر من 50',
            sublabel: 'واجهة مبسّطة',
            active: !isYouth,
            onTap: () => onChanged(65),
            activeColor: AppColors.elderlyAccent,
          ),
        ),
      ],
    );
  }
}

class _ToggleBtn extends StatelessWidget {
  final String label;
  final String sublabel;
  final bool active;
  final VoidCallback onTap;
  final Color activeColor;

  const _ToggleBtn({
    required this.label,
    required this.sublabel,
    required this.active,
    required this.onTap,
    this.activeColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: active ? activeColor : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: active ? activeColor : Colors.grey.shade200, width: 2),
        ),
        child: Column(
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : AppColors.textSecondary),
                textAlign: TextAlign.center),
            const SizedBox(height: 2),
            Text(sublabel,
                style: TextStyle(
                    fontSize: 10,
                    color: active
                        ? Colors.white70
                        : AppColors.textSecondary.withOpacity(.6)),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  ══════════  RAW MODE  ══════════
// ─────────────────────────────────────────────
// ─────────────────────────────────────────────
//  RAW MODE — AREA / PHARMACY DATA
// ─────────────────────────────────────────────
class AreaPharmacy {
  final String name;
  final String phone;

  const AreaPharmacy({required this.name, required this.phone});
}

class AreaData {
  final String areaName;
  final List<AreaPharmacy> pharmacies;

  const AreaData({required this.areaName, required this.pharmacies});
}

const List<AreaData> rawAreas = [
  AreaData(areaName: 'سيف الدولة', pharmacies: [
    AreaPharmacy(name: 'صيدلية الرازي', phone: '0933100001'),
    AreaPharmacy(name: 'صيدلية الشفاء', phone: '0944200002'),
    AreaPharmacy(name: 'صيدلية النهضة', phone: '0955300003'),
  ]),
  AreaData(areaName: 'الفرقان', pharmacies: [
    AreaPharmacy(name: 'صيدلية النور', phone: '0933123456'),
    AreaPharmacy(name: 'صيدلية الأمل', phone: '0944987654'),
    AreaPharmacy(name: 'صيدلية الهلال', phone: '0911445566'),
  ]),
  AreaData(areaName: 'الحمدانية', pharmacies: [
    AreaPharmacy(name: 'صيدلية الياسمين', phone: '0966400001'),
    AreaPharmacy(name: 'صيدلية السلامة', phone: '0933400002'),
  ]),
  AreaData(areaName: 'الجميلية', pharmacies: [
    AreaPharmacy(name: 'صيدلية الحياة', phone: '0944500001'),
    AreaPharmacy(name: 'صيدلية المستقبل', phone: '0955500002'),
    AreaPharmacy(name: 'صيدلية الوفاء', phone: '0966500003'),
  ]),
  AreaData(areaName: 'السبيل', pharmacies: [
    AreaPharmacy(name: 'صيدلية الإخاء', phone: '0933600001'),
    AreaPharmacy(name: 'صيدلية الأندلس', phone: '0911600002'),
  ]),
  AreaData(areaName: 'العزيزية', pharmacies: [
    AreaPharmacy(name: 'صيدلية الخير', phone: '0944700001'),
    AreaPharmacy(name: 'صيدلية الكرم', phone: '0955700002'),
    AreaPharmacy(name: 'صيدلية الفرح', phone: '0966700003'),
  ]),
  AreaData(areaName: 'المشارقة', pharmacies: [
    AreaPharmacy(name: 'صيدلية الربيع', phone: '0933800001'),
    AreaPharmacy(name: 'صيدلية الوردة', phone: '0944800002'),
  ]),
];

// ─────────────────────────────────────────────
//  RAW MODE SHELL
// ─────────────────────────────────────────────
class RawModeShell extends StatefulWidget {
  final int userAge;
  const RawModeShell({super.key, required this.userAge});

  @override
  State<RawModeShell> createState() => _RawModeShellState();
}

class _RawModeShellState extends State<RawModeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('داواء لينك',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                  builder: (_) => const SplashScreen(
                      onModeSelected: _noop,
                      appMode: AppMode.raw,
                      userAge: 28)),
            ),
            child: const Text('↩ تغيير',
                style: TextStyle(color: AppColors.primary)),
          )
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          const RawHomeTab(),
          const RawSearchTab(),
          const RawOrdersPlaceholder(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'البحث'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'الطلبات'),
        ],
      ),
    );
  }
}

// ignore: non_constant_identifier_names
void _noop(AppMode m, int a) {}

// ─────────────────────────────────────────────
//  RAW HOME TAB — Areas + Pharmacies
// ─────────────────────────────────────────────
class RawHomeTab extends StatelessWidget {
  const RawHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      itemCount: rawAreas.length,
      itemBuilder: (ctx, i) => _RawAreaSection(area: rawAreas[i]),
    );
  }
}

class _RawAreaSection extends StatefulWidget {
  final AreaData area;
  const _RawAreaSection({required this.area});

  @override
  State<_RawAreaSection> createState() => _RawAreaSectionState();
}

class _RawAreaSectionState extends State<_RawAreaSection> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // Area header — tappable to expand/collapse
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius:
            const BorderRadius.vertical(top: Radius.circular(8)),
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: _expanded
                    ? const BorderRadius.vertical(top: Radius.circular(8))
                    : BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    widget.area.areaName,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                  ),
                  const Spacer(),
                  Text(
                    '${widget.area.pharmacies.length} صيدليات',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),

          // Pharmacies list
          if (_expanded)
            ...widget.area.pharmacies.asMap().entries.map((e) {
              final idx = e.key;
              final p = e.value;
              return Column(
                children: [
                  if (idx > 0)
                    Divider(height: 1, color: Colors.grey.shade200),
                  _RawPharmacyRow(pharmacy: p),
                ],
              );
            }),
        ],
      ),
    );
  }
}

class _RawPharmacyRow extends StatelessWidget {
  final AreaPharmacy pharmacy;
  const _RawPharmacyRow({required this.pharmacy});

  void _callPharmacy(BuildContext context) {
    // On real device this would launch tel: URI
    // For prototype we show a SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('📞 الاتصال بـ ${pharmacy.name}: ${pharmacy.phone}'),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.local_pharmacy_outlined,
              color: AppColors.textSecondary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pharmacy.name,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                ),
                const SizedBox(height: 3),
                Text(
                  pharmacy.phone,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => _callPharmacy(context),
            icon: const Icon(Icons.phone, size: 16),
            label: const Text('اتصال', style: TextStyle(fontSize: 13)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  RAW SEARCH TAB — filter by area name
// ─────────────────────────────────────────────
class RawSearchTab extends StatefulWidget {
  const RawSearchTab({super.key});

  @override
  State<RawSearchTab> createState() => _RawSearchTabState();
}

class _RawSearchTabState extends State<RawSearchTab> {
  final _ctrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<AreaData> get _results {
    if (_query.trim().isEmpty) return [];
    return rawAreas
        .where((a) => a.areaName.contains(_query.trim()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search field
          TextField(
            controller: _ctrl,
            onChanged: (v) => setState(() => _query = v),
            textDirection: TextDirection.rtl,
            decoration: InputDecoration(
              labelText: 'ابحث عن منطقة',
              hintText: 'مثال: سيف الدولة',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.location_on),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _ctrl.clear();
                    setState(() => _query = '');
                  })
                  : null,
            ),
          ),
          const SizedBox(height: 16),

          // Results
          if (_query.trim().isEmpty) ...[
            const SizedBox(height: 40),
            const Icon(Icons.search, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            const Text(
              'اكتب اسم المنطقة لتظهر لك صيدلياتها',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
            ),
          ] else if (_results.isEmpty) ...[
            const SizedBox(height: 40),
            const Icon(Icons.search_off, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              'لا توجد نتائج لـ "$_query"',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 15),
            ),
          ] else ...[
            Text('${_results.length} منطقة — ${_results.fold(0, (s, a) => s + a.pharmacies.length)} صيدلية',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: _results.length,
                itemBuilder: (ctx, i) =>
                    _RawAreaSection(area: _results[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  RAW ORDERS — placeholder (not needed yet)
// ─────────────────────────────────────────────
class RawOrdersPlaceholder extends StatelessWidget {
  const RawOrdersPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hourglass_empty_rounded,
              size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'قسم الطلبات\nقيد التطوير',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 18,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                height: 1.6),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  ══════════  ADVANCED MODE SHELL  ══════════
// ─────────────────────────────────────────────
class AdvancedModeShell extends StatefulWidget {
  final int userAge;
  const AdvancedModeShell({super.key, required this.userAge});

  @override
  State<AdvancedModeShell> createState() => _AdvancedModeShellState();
}

class _AdvancedModeShellState extends State<AdvancedModeShell> {
  int _tab = 0;
  late int _userAge;
  late List<Reservation> _reservations;

  @override
  void initState() {
    super.initState();
    _userAge = widget.userAge;
    _reservations = MockData.reservations;
  }

  bool get isElderly => _userAge > 50;

  void _goToSettings() async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
          builder: (_) => SettingsScreen(
              currentAge: _userAge,
              onChanged: (age) => setState(() => _userAge = age))),
    );
    if (result != null) {
      setState(() => _userAge = result['age'] as int);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isElderly) {
      return ElderlyShell(
        userAge: _userAge,
        reservations: _reservations,
        onSettingsTap: _goToSettings,
        onReservationUpdated: (r) => setState(() {}),
      );
    }
    return YouthShell(
      userAge: _userAge,
      reservations: _reservations,
      tab: _tab,
      onTabChange: (t) => setState(() => _tab = t),
      onSettingsTap: _goToSettings,
      onReservationAdded: (r) => setState(() => _reservations.add(r)),
    );
  }
}

// ─────────────────────────────────────────────
//  SETTINGS SCREEN (change mode/age mid-app)
// ─────────────────────────────────────────────
class SettingsScreen extends StatefulWidget {
  final int currentAge;
  final ValueChanged<int> onChanged;
  const SettingsScreen(
      {super.key, required this.currentAge, required this.onChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late int _age;

  @override
  void initState() {
    super.initState();
    _age = widget.currentAge;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('تغيير الفئة العمرية للعرض:',
                style: TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 16),
            _AgeToggle(
                selectedAge: _age,
                onChanged: (a) => setState(() => _age = a)),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                widget.onChanged(_age);
                Navigator.of(context).pop({'age': _age});
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('تطبيق التغييرات',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                    builder: (_) => SplashScreen(
                        onModeSelected: _noop,
                        appMode: AppMode.advanced,
                        userAge: _age)),
                    (_) => false,
              ),
              child: const Text('العودة لشاشة الاختيار'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  ══════  YOUTH LAYOUT (Age < 50)  ══════
// ─────────────────────────────────────────────
class YouthShell extends StatelessWidget {
  final int userAge;
  final List<Reservation> reservations;
  final int tab;
  final ValueChanged<int> onTabChange;
  final VoidCallback onSettingsTap;
  final ValueChanged<Reservation> onReservationAdded;

  const YouthShell({
    super.key,
    required this.userAge,
    required this.reservations,
    required this.tab,
    required this.onTabChange,
    required this.onSettingsTap,
    required this.onReservationAdded,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: [
          YouthHomeScreen(onSettingsTap: onSettingsTap, onReservationAdded: onReservationAdded),
          YouthSearchScreen(onReservationAdded: onReservationAdded),
          YouthOrdersScreen(reservations: reservations),
          YouthProfileScreen(onSettingsTap: onSettingsTap),
        ],
      ),
      bottomNavigationBar: _YouthNavBar(
          currentIndex: tab, onTap: onTabChange),
    );
  }
}

class _YouthNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _YouthNavBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(.08),
              blurRadius: 20,
              offset: const Offset(0, -4))
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                  icon: Icons.home_rounded,
                  label: 'الرئيسية',
                  active: currentIndex == 0,
                  onTap: () => onTap(0)),
              _NavItem(
                  icon: Icons.search_rounded,
                  label: 'بحث',
                  active: currentIndex == 1,
                  onTap: () => onTap(1)),
              _NavItem(
                  icon: Icons.receipt_long_rounded,
                  label: 'طلباتي',
                  active: currentIndex == 2,
                  onTap: () => onTap(2)),
              _NavItem(
                  icon: Icons.person_rounded,
                  label: 'حسابي',
                  active: currentIndex == 3,
                  onTap: () => onTap(3)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem(
      {required this.icon,
        required this.label,
        required this.active,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary.withOpacity(.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: active ? AppColors.primary : AppColors.textSecondary,
                size: 24),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                    active ? FontWeight.w700 : FontWeight.w400,
                    color: active
                        ? AppColors.primary
                        : AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

// ─── Youth Home Screen ───
class YouthHomeScreen extends StatefulWidget {
  final VoidCallback onSettingsTap;
  final ValueChanged<Reservation> onReservationAdded;
  const YouthHomeScreen({super.key, required this.onSettingsTap, required this.onReservationAdded});

  @override
  State<YouthHomeScreen> createState() => _YouthHomeScreenState();
}

class _YouthHomeScreenState extends State<YouthHomeScreen> {
  int _selectedCategory = 0;

  List<Medicine> get _filtered {
    if (_selectedCategory == 0) return MockData.medicines;
    final cat = MockData.categories[_selectedCategory - 1];
    return MockData.medicines.where((m) => m.category == cat).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildBanner()),
          SliverToBoxAdapter(child: _buildCategories()),
          SliverToBoxAdapter(child: _buildNearbyHeader()),
          SliverToBoxAdapter(child: _buildPharmacyList()),
          SliverToBoxAdapter(child: _buildMedsHeader()),
          SliverPadding(
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                  if (i >= _filtered.length) return null;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _MedicineCard(
                      medicine: _filtered[i],
                      onTap: () => Navigator.of(ctx).push(MaterialPageRoute(
                          builder: (_) => MedicineDetailScreen(
                              medicine: _filtered[i],
                              onReservationAdded: widget.onReservationAdded))),
                    ),
                  );
                },
                childCount: _filtered.length,
              ),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding:
      EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, bottom: 16, left: 16, right: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on,
                        color: AppColors.primary, size: 16),
                    const SizedBox(width: 4),
                    Text('حلب، الفرقان',
                        style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 4),
                const Text('مرحباً، مالك 👋',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary)),
              ],
            ),
          ),
          GestureDetector(
            onTap: widget.onSettingsTap,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(.1),
                shape: BoxShape.circle,
              ),
              child:
              const Icon(Icons.tune_rounded, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      margin: const EdgeInsets.all(16),
      height: 150,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1DB954), Color(0xFF0D8A3A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text('احجز دواءك الآن',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900)),
                SizedBox(height: 6),
                Text('من أقرب صيدلية\nفي حي الفرقان',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        height: 1.5)),
              ],
            ),
          ),
          const Text('🏥', style: TextStyle(fontSize: 64)),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text('التصنيفات',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary)),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: MockData.categories.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (ctx, i) {
              final label = i == 0 ? 'الكل' : MockData.categories[i - 1];
              final active = _selectedCategory == i;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: active
                            ? AppColors.primary
                            : Colors.grey.shade200),
                  ),
                  child: Text(label,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? Colors.white
                              : AppColors.textSecondary)),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildNearbyHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('صيدليات قريبة 📍',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary)),
          Text('عرض الكل',
              style: TextStyle(
                  fontSize: 13,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildPharmacyList() {
    return SizedBox(
      height: 170,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: MockData.pharmacies.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (ctx, i) {
          final p = MockData.pharmacies[i];
          return _PharmacyCard(pharmacy: p);
        },
      ),
    );
  }

  Widget _buildMedsHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Text('الأدوية المتاحة 💊',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary)),
    );
  }
}

class _PharmacyCard extends StatelessWidget {
  final Pharmacy pharmacy;
  const _PharmacyCard({required this.pharmacy});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(.06),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                    child: Text('🏪', style: TextStyle(fontSize: 22))),
              ),
              if (pharmacy.hasDelivery)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withOpacity(.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('ديليفري',
                      style: TextStyle(
                          fontSize: 10,
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(pharmacy.name,
              style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: AppColors.textPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(pharmacy.area,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary)),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.star_rounded,
                      color: AppColors.star, size: 14),
                  const SizedBox(width: 2),
                  Text(pharmacy.rating.toString(),
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.near_me_rounded,
                      size: 12, color: AppColors.textSecondary),
                  const SizedBox(width: 2),
                  Text(pharmacy.distance,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textSecondary)),
                ],
              )
            ],
          )
        ],
      ),
    );
  }
}

class _MedicineCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onTap;
  const _MedicineCard({required this.medicine, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(.05),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.tagBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                  child:
                  Text(medicine.icon, style: const TextStyle(fontSize: 28))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(medicine.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.tagBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(medicine.category,
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.tagText,
                            fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 4),
                  Text('متوفر في ${medicine.stock} صيدليات',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded,
                color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

// ─── Medicine Detail Screen ───
class MedicineDetailScreen extends StatefulWidget {
  final Medicine medicine;
  final ValueChanged<Reservation> onReservationAdded;
  const MedicineDetailScreen(
      {super.key, required this.medicine, required this.onReservationAdded});

  @override
  State<MedicineDetailScreen> createState() => _MedicineDetailScreenState();
}

class _MedicineDetailScreenState extends State<MedicineDetailScreen> {
  bool _reserved = false;
  bool _deliveryReserved = false;
  String? _selectedPharmacy;

  List<Pharmacy> get _nearbyPharmacies => MockData.pharmacies
      .where((p) => p.availableMeds.contains(widget.medicine.name))
      .toList();

  void _reserve(bool isDelivery) {
    if (_selectedPharmacy == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('يرجى اختيار صيدلية أولاً'),
            backgroundColor: Colors.red),
      );
      return;
    }
    setState(() {
      if (isDelivery) {
        _deliveryReserved = true;
      } else {
        _reserved = true;
      }
    });
    widget.onReservationAdded(Reservation(
      medicineName: widget.medicine.name,
      pharmacyName: _selectedPharmacy!,
      reservedAt: 'الآن',
      status: ReservationStatus.reserved,
      hoursLeft: 10,
    ));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(isDelivery
              ? '✅ تم طلب ديليفري بنجاح!'
              : '✅ تم الحجز بنجاح!'),
          backgroundColor: AppColors.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1DB954), Color(0xFF0A6B2E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Text(widget.medicine.icon,
                      style: const TextStyle(fontSize: 80)),
                ),
              ),
            ),
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 18),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Info card
                  _InfoCard(medicine: widget.medicine),
                  const SizedBox(height: 16),

                  // Map visual mock
                  _MockMapCard(pharmacies: _nearbyPharmacies),
                  const SizedBox(height: 16),

                  // Pharmacy selector
                  _PharmacySelector(
                    pharmacies: _nearbyPharmacies,
                    selected: _selectedPharmacy,
                    onSelect: (p) =>
                        setState(() => _selectedPharmacy = p),
                  ),
                  const SizedBox(height: 20),

                  // CTA Buttons
                  ElevatedButton.icon(
                    onPressed:
                    (_reserved || _deliveryReserved) ? null : () => _reserve(false),
                    icon: Icon(_reserved
                        ? Icons.check_circle_rounded
                        : Icons.bookmark_add_rounded),
                    label: Text(_reserved
                        ? 'تم الحجز بنجاح ✅'
                        : 'احجز الآن'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _reserved
                          ? Colors.grey.shade400
                          : AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      textStyle: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed:
                    (_reserved || _deliveryReserved) ? null : () => _reserve(true),
                    icon: Icon(_deliveryReserved
                        ? Icons.check_circle_rounded
                        : Icons.delivery_dining_rounded),
                    label: Text(_deliveryReserved
                        ? 'تم طلب الديليفري ✅'
                        : 'احجز ديليفري 🛵'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _deliveryReserved
                          ? Colors.grey.shade400
                          : AppColors.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      textStyle: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('📞 جاري الاتصال بالصيدلية...')),
                      );
                    },
                    icon: const Icon(Icons.phone_rounded,
                        color: AppColors.elderlyAccent),
                    label: const Text('اتصل بالصيدلية',
                        style: TextStyle(
                            color: AppColors.elderlyAccent,
                            fontWeight: FontWeight.w700)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(
                          color: AppColors.elderlyAccent, width: 2),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      textStyle: const TextStyle(fontSize: 15),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Medicine medicine;
  const _InfoCard({required this.medicine});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(medicine.name,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.tagBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(medicine.category,
                    style: const TextStyle(
                        color: AppColors.tagText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Text('الجرعة: ${medicine.dose}',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 12),
          Text(medicine.description,
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.6)),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.local_pharmacy_rounded,
                  color: AppColors.primary, size: 16),
              const SizedBox(width: 6),
              Text('متوفر في ${medicine.stock} صيدليات قريبة',
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MockMapCard extends StatelessWidget {
  final List<Pharmacy> pharmacies;
  const _MockMapCard({required this.pharmacies});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFFE8F5E9),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Grid lines (fake map)
          CustomPaint(
            size: const Size(double.infinity, 160),
            painter: _MapGridPainter(),
          ),
          // Pharmacy pins
          for (var i = 0; i < pharmacies.length && i < 4; i++)
            Positioned(
              left: 40.0 + i * 70,
              top: 40.0 + (i % 2) * 60,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: i == 0 ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(.1),
                            blurRadius: 6)
                      ],
                    ),
                    child: Text(
                      pharmacies[i].name.replaceAll('صيدلية ', ''),
                      style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: i == 0
                              ? Colors.white
                              : AppColors.textPrimary),
                    ),
                  ),
                  Icon(Icons.location_pin,
                      color:
                      i == 0 ? AppColors.primary : Colors.red.shade300,
                      size: 22),
                ],
              ),
            ),
          // "أنت هنا" label
          Positioned(
            right: 12,
            bottom: 12,
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(.08),
                      blurRadius: 8)
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.my_location_rounded,
                      color: AppColors.elderlyAccent, size: 14),
                  SizedBox(width: 4),
                  Text('أنت هنا',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.elderlyAccent)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green.withOpacity(.15)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class _PharmacySelector extends StatelessWidget {
  final List<Pharmacy> pharmacies;
  final String? selected;
  final ValueChanged<String> onSelect;
  const _PharmacySelector(
      {required this.pharmacies, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('اختر الصيدلية:',
            style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: AppColors.textPrimary)),
        const SizedBox(height: 10),
        ...pharmacies.map((p) {
          final isSelected = selected == '${p.name} - ${p.area}';
          return GestureDetector(
            onTap: () => onSelect('${p.name} - ${p.area}'),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(.08)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : Colors.grey.shade200,
                    width: isSelected ? 2 : 1),
              ),
              child: Row(
                children: [
                  Icon(
                      isSelected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: isSelected
                          ? AppColors.primary
                          : Colors.grey.shade400,
                      size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${p.name} - ${p.area}',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textPrimary)),
                        const SizedBox(height: 2),
                        Text('${p.distance} • ${p.rating}⭐',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  if (p.hasDelivery)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('ديليفري',
                          style: TextStyle(
                              fontSize: 10,
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ─── Youth Search Screen ───
class YouthSearchScreen extends StatefulWidget {
  final ValueChanged<Reservation> onReservationAdded;
  const YouthSearchScreen({super.key, required this.onReservationAdded});

  @override
  State<YouthSearchScreen> createState() => _YouthSearchScreenState();
}

class _YouthSearchScreenState extends State<YouthSearchScreen> {
  String _query = '';

  List<Medicine> get _results => _query.isEmpty
      ? MockData.medicines
      : MockData.medicines
      .where((m) => m.name.contains(_query) || m.category.contains(_query))
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                children: [
                  const Text('البحث عن دواء',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 14),
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن اسم الدواء...',
                      hintStyle: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 14),
                      prefixIcon: const Icon(Icons.search_rounded,
                          color: AppColors.primary),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _results.isEmpty
                  ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('😔', style: TextStyle(fontSize: 48)),
                    SizedBox(height: 12),
                    Text('لا توجد نتائج',
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              )
                  : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _results.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (ctx, i) => _MedicineCard(
                  medicine: _results[i],
                  onTap: () => Navigator.push(
                    ctx,
                    MaterialPageRoute(
                        builder: (_) => MedicineDetailScreen(
                            medicine: _results[i],
                            onReservationAdded: widget.onReservationAdded)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Youth Orders Screen ───
class YouthOrdersScreen extends StatefulWidget {
  final List<Reservation> reservations;
  const YouthOrdersScreen({super.key, required this.reservations});

  @override
  State<YouthOrdersScreen> createState() => _YouthOrdersScreenState();
}

class _YouthOrdersScreenState extends State<YouthOrdersScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: const Text('طلباتي',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary)),
              ),
            ),
            if (widget.reservations.isEmpty)
              const SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('📋', style: TextStyle(fontSize: 56)),
                      SizedBox(height: 12),
                      Text('لا توجد حجوزات بعد',
                          style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (ctx, i) {
                      if (i >= widget.reservations.length) return null;
                      final r = widget.reservations[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _OrderCard(reservation: r),
                      );
                    },
                    childCount: widget.reservations.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatefulWidget {
  final Reservation reservation;
  const _OrderCard({required this.reservation});

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  late ReservationStatus _status;

  @override
  void initState() {
    super.initState();
    _status = widget.reservation.status;
  }

  void _advanceStatus() {
    final statuses = ReservationStatus.values;
    final idx = statuses.indexOf(_status);
    if (idx < statuses.length - 1) {
      setState(() => _status = statuses[idx + 1]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(.05),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(.06),
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.reservation.medicineName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 3),
                    Text(widget.reservation.pharmacyName,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
                _StatusBadge(status: _status),
              ],
            ),
          ),

          // Tracker
          Padding(
            padding: const EdgeInsets.all(16),
            child: _StepTracker(status: _status),
          ),

          // Advance button (for demo)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextButton(
              onPressed: _status != ReservationStatus.delivered
                  ? _advanceStatus
                  : null,
              child: Text(
                  _status == ReservationStatus.delivered
                      ? '✅ تم التسليم'
                      : 'محاكاة التقدم التالي →',
                  style: TextStyle(
                      color: _status == ReservationStatus.delivered
                          ? Colors.grey
                          : AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final ReservationStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;
    switch (status) {
      case ReservationStatus.reserved:
        bg = Colors.blue.shade50;
        fg = Colors.blue.shade700;
        label = 'محجوز';
        break;
      case ReservationStatus.preparing:
        bg = Colors.orange.shade50;
        fg = Colors.orange.shade700;
        label = 'قيد التجهيز';
        break;
      case ReservationStatus.ready:
        bg = AppColors.tagBg;
        fg = AppColors.primaryDark;
        label = 'جاهز للاستلام';
        break;
      case ReservationStatus.delivered:
        bg = Colors.grey.shade100;
        fg = Colors.grey.shade600;
        label = 'تم التسليم';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}

class _StepTracker extends StatelessWidget {
  final ReservationStatus status;
  const _StepTracker({required this.status});

  @override
  Widget build(BuildContext context) {
    const steps = [
      ('تم الحجز', Icons.bookmark_added_rounded),
      ('جاري التجهيز', Icons.hourglass_top_rounded),
      ('جاهز للاستلام', Icons.storefront_rounded),
      ('تم التسليم', Icons.check_circle_rounded),
    ];
    final currentIdx = status.index;

    return Row(
      children: List.generate(steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          final stepIdx = i ~/ 2;
          final active = stepIdx < currentIdx;
          return Expanded(
            child: Container(
              height: 3,
              color: active ? AppColors.primary : Colors.grey.shade200,
            ),
          );
        }
        final stepIdx = i ~/ 2;
        final done = stepIdx < currentIdx;
        final current = stepIdx == currentIdx;
        return Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: done
                    ? AppColors.primary
                    : current
                    ? AppColors.primary.withOpacity(.15)
                    : Colors.grey.shade100,
                shape: BoxShape.circle,
                border: current
                    ? Border.all(color: AppColors.primary, width: 2)
                    : null,
              ),
              child: Icon(
                steps[stepIdx].$2,
                size: 18,
                color: done
                    ? Colors.white
                    : current
                    ? AppColors.primary
                    : Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: 60,
              child: Text(steps[stepIdx].$1,
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: current || done
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: current || done
                          ? AppColors.primary
                          : AppColors.textSecondary),
                  textAlign: TextAlign.center,
                  maxLines: 2),
            ),
          ],
        );
      }),
    );
  }
}

// ─── Youth Profile Screen ───
class YouthProfileScreen extends StatelessWidget {
  final VoidCallback onSettingsTap;
  const YouthProfileScreen({super.key, required this.onSettingsTap});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: AppColors.primary.withOpacity(.15),
                      child: const Text('م',
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary)),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('مالك خياط',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary)),
                          SizedBox(height: 4),
                          Text('حلب — الفرقان',
                              style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _ProfileMenuGroup(items: const [
                _ProfileMenuItem(
                    icon: Icons.medication_rounded,
                    label: 'ملفي الدوائي',
                    sub: '3 أدوية مزمنة مسجّلة'),
                _ProfileMenuItem(
                    icon: Icons.family_restroom_rounded,
                    label: 'إدارة العائلة',
                    sub: 'والدي — عمر 68 سنة'),
                _ProfileMenuItem(
                    icon: Icons.location_on_rounded,
                    label: 'عنواني',
                    sub: 'حلب، الفرقان، شارع الوحدة'),
              ]),
              const SizedBox(height: 16),
              _ProfileMenuGroup(items: [
                _ProfileMenuItem(
                    icon: Icons.settings_rounded,
                    label: 'الإعدادات والواجهة',
                    sub: 'تبديل الوضع والفئة العمرية',
                    onTap: onSettingsTap),
                const _ProfileMenuItem(
                    icon: Icons.info_rounded,
                    label: 'عن التطبيق',
                    sub: 'داواء لينك v1.0 — حلب 2025'),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuGroup extends StatelessWidget {
  final List<_ProfileMenuItem> items;
  const _ProfileMenuGroup({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(.04),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: items.asMap().entries.map((e) {
          return Column(
            children: [
              e.value,
              if (e.key < items.length - 1)
                const Divider(height: 1, indent: 56),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final VoidCallback? onTap;

  const _ProfileMenuItem(
      {required this.icon,
        required this.label,
        required this.sub,
        this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap ?? () {},
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.tagBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(label,
          style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: AppColors.textPrimary)),
      subtitle: Text(sub,
          style: const TextStyle(
              fontSize: 11, color: AppColors.textSecondary)),
      trailing: const Icon(Icons.chevron_left_rounded,
          color: AppColors.textSecondary, size: 20),
    );
  }
}

// ─────────────────────────────────────────────
//  ══════  ELDERLY LAYOUT (Age > 50)  ══════
// ─────────────────────────────────────────────
class ElderlyShell extends StatefulWidget {
  final int userAge;
  final List<Reservation> reservations;
  final VoidCallback onSettingsTap;
  final ValueChanged<Reservation> onReservationUpdated;

  const ElderlyShell({
    super.key,
    required this.userAge,
    required this.reservations,
    required this.onSettingsTap,
    required this.onReservationUpdated,
  });

  @override
  State<ElderlyShell> createState() => _ElderlyShellState();
}

class _ElderlyShellState extends State<ElderlyShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: IndexedStack(
        index: _tab,
        children: [
          ElderlyHomeScreen(
              reservations: widget.reservations,
              onSettingsTap: widget.onSettingsTap),
          ElderlyProfileScreen(onSettingsTap: widget.onSettingsTap),
        ],
      ),
      bottomNavigationBar: _ElderlyNavBar(
          currentIndex: _tab,
          onTap: (i) => setState(() => _tab = i)),
    );
  }
}

class _ElderlyNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _ElderlyNavBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(.08),
              blurRadius: 16,
              offset: const Offset(0, -4))
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _ElderlyNavBtn(
                icon: Icons.home_rounded,
                label: 'الرئيسية',
                active: currentIndex == 0,
                onTap: () => onTap(0)),
            _ElderlyNavBtn(
                icon: Icons.person_rounded,
                label: 'حسابي',
                active: currentIndex == 1,
                onTap: () => onTap(1)),
          ],
        ),
      ),
    );
  }
}

class _ElderlyNavBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ElderlyNavBtn(
      {required this.icon,
        required this.label,
        required this.active,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
        const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
        decoration: BoxDecoration(
          color: active
              ? AppColors.elderlyAccent.withOpacity(.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 32,
                color: active
                    ? AppColors.elderlyAccent
                    : Colors.grey.shade400),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: active
                        ? AppColors.elderlyAccent
                        : Colors.grey.shade400)),
          ],
        ),
      ),
    );
  }
}

// ─── Elderly Home Screen ───
class ElderlyHomeScreen extends StatefulWidget {
  final List<Reservation> reservations;
  final VoidCallback onSettingsTap;
  const ElderlyHomeScreen(
      {super.key, required this.reservations, required this.onSettingsTap});

  @override
  State<ElderlyHomeScreen> createState() => _ElderlyHomeScreenState();
}

class _ElderlyHomeScreenState extends State<ElderlyHomeScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  bool _listening = false;

  List<Medicine> get _results => _query.isEmpty
      ? []
      : MockData.medicines
      .where((m) =>
  m.name.contains(_query) || m.category.contains(_query))
      .toList();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _simulateVoice() async {
    setState(() => _listening = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _listening = false;
        _searchCtrl.text = 'أملوديبين';
        _query = 'أملوديبين';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('داواء لينك 💊',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary)),
                  GestureDetector(
                    onTap: widget.onSettingsTap,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.elderlyAccent.withOpacity(.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.tune_rounded,
                          color: AppColors.elderlyAccent, size: 24),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 8),
              const Text('مرحباً أبو مالك 👋',
                  style: TextStyle(
                      fontSize: 20,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 28),

              // BIG search bar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: _listening
                          ? Colors.red.shade300
                          : AppColors.elderlyAccent.withOpacity(.3),
                      width: 2.5),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.elderlyAccent.withOpacity(.1),
                        blurRadius: 16,
                        offset: const Offset(0, 6))
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _query = v),
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary),
                        decoration: const InputDecoration(
                          hintText: 'ابحث عن دوائك المقطوع',
                          hintStyle: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 18,
                              fontWeight: FontWeight.w500),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(20),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _simulateVoice,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.all(12),
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: _listening
                              ? Colors.red.shade500
                              : AppColors.elderlyAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                            _listening
                                ? Icons.mic_rounded
                                : Icons.mic_none_rounded,
                            color: Colors.white,
                            size: 28),
                      ),
                    ),
                  ],
                ),
              ),

              if (_listening) ...[
                const SizedBox(height: 12),
                const Center(
                  child: Text('🎤 جاري الاستماع...',
                      style: TextStyle(
                          color: Colors.red,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                ),
              ],

              // Search results
              if (_results.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Text('نتائج البحث:',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                ..._results.map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ElderlyMedicineCard(medicine: m),
                )),
              ],

              const SizedBox(height: 28),

              // Active reservations
              const Text('حجوزاتك الفعّالة',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 14),
              ...widget.reservations.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _ElderlyReservationCard(reservation: r),
              )),

              const SizedBox(height: 28),

              // Help footer
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3CD),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.amber.shade300, width: 2),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: Colors.amber, size: 36),
                    const SizedBox(height: 10),
                    const Text(
                      'إذا لم تكن على دراية بكيفية إضافة معلوماتك، يرجى زيارة الصيدلاني الأقرب لمنزلك لمساعدتك فوراً',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF7B5E00),
                          height: 1.6),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('📞 جاري الاتصال بخط الدعم...')),
                        );
                      },
                      icon: const Icon(Icons.support_agent_rounded,
                          size: 22),
                      label: const Text('اتصل بالدعم',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ElderlyMedicineCard extends StatefulWidget {
  final Medicine medicine;
  const _ElderlyMedicineCard({required this.medicine});

  @override
  State<_ElderlyMedicineCard> createState() => _ElderlyMedicineCardState();
}

class _ElderlyMedicineCardState extends State<_ElderlyMedicineCard> {
  bool _reserved = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(.06),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(widget.medicine.icon,
                  style: const TextStyle(fontSize: 40)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.medicine.name,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 4),
                    Text(widget.medicine.category,
                        style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _reserved
                ? null
                : () => setState(() => _reserved = true),
            style: ElevatedButton.styleFrom(
              backgroundColor:
              _reserved ? Colors.grey.shade300 : AppColors.elderlyAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              textStyle: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800),
            ),
            child: Text(_reserved ? '✅ تم الحجز بنجاح' : 'احجز هذا الدواء'),
          ),
        ],
      ),
    );
  }
}

class _ElderlyReservationCard extends StatefulWidget {
  final Reservation reservation;
  const _ElderlyReservationCard({required this.reservation});

  @override
  State<_ElderlyReservationCard> createState() =>
      _ElderlyReservationCardState();
}

class _ElderlyReservationCardState extends State<_ElderlyReservationCard> {
  late int _hoursLeft;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _hoursLeft = widget.reservation.hoursLeft;
    // Simulate countdown (minutes for demo, scaled)
    _timer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (_hoursLeft > 0) setState(() => _hoursLeft--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Color get _urgencyColor {
    if (_hoursLeft <= 2) return Colors.red.shade600;
    if (_hoursLeft <= 5) return Colors.orange.shade600;
    return AppColors.elderlyAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: _urgencyColor.withOpacity(.3), width: 2),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(.05),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top strip with timer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: _urgencyColor.withOpacity(.08),
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.reservation.medicineName,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary)),
                      const SizedBox(height: 3),
                      Text(widget.reservation.pharmacyName,
                          style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                // Countdown badge
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _urgencyColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text('$_hoursLeft',
                          style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1)),
                      const Text('ساعة',
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.white70,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Urgency message
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '$_hoursLeft ساعات للحجز — سارع للاستلام قبل الإلغاء التلقائي',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _urgencyColor,
                  height: 1.4),
              textAlign: TextAlign.center,
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('📞 جاري الاتصال بالصيدلية...')),
                );
              },
              icon: const Icon(Icons.phone_rounded, size: 22),
              label: const Text('اتصل بالصيدلية الآن',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.elderlyAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Elderly Profile Screen ───
class ElderlyProfileScreen extends StatelessWidget {
  final VoidCallback onSettingsTap;
  const ElderlyProfileScreen({super.key, required this.onSettingsTap});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Profile hero
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(.06),
                        blurRadius: 16,
                        offset: const Offset(0, 6))
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor:
                      AppColors.elderlyAccent.withOpacity(.12),
                      child: const Text('م',
                          style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w900,
                              color: AppColors.elderlyAccent)),
                    ),
                    const SizedBox(height: 16),
                    const Text('مالك',
                        style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.elderlyAccent.withOpacity(.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('التابع: والدي',
                          style: TextStyle(
                              fontSize: 16,
                              color: AppColors.elderlyAccent,
                              fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Big navigation buttons
              const Text('الخيارات:',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 14),
              _ElderlyNavTile(
                  icon: Icons.medication_rounded,
                  label: 'ملفي الدوائي',
                  sub: '3 أدوية مزمنة مسجّلة',
                  color: AppColors.primary),
              const SizedBox(height: 12),
              _ElderlyNavTile(
                  icon: Icons.family_restroom_rounded,
                  label: 'إدارة العائلة',
                  sub: 'أضف أفراد عائلتك لمتابعة أدويتهم',
                  color: AppColors.secondary),
              const SizedBox(height: 12),
              _ElderlyNavTile(
                  icon: Icons.location_on_rounded,
                  label: 'عنواني',
                  sub: 'حلب، الفرقان',
                  color: AppColors.elderlyAccent),
              const SizedBox(height: 12),
              _ElderlyNavTile(
                  icon: Icons.tune_rounded,
                  label: 'الإعدادات والواجهة',
                  sub: 'تبديل الوضع والفئة العمرية',
                  color: Colors.grey.shade600,
                  onTap: onSettingsTap),
              const SizedBox(height: 28),

              // Help
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3CD),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: Colors.amber.shade300, width: 2),
                ),
                child: const Text(
                  'إذا لم تكن على دراية بكيفية إضافة معلوماتك، يرجى زيارة الصيدلاني الأقرب لمنزلك لمساعدتك فوراً',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7B5E00),
                      height: 1.6),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ElderlyNavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final Color color;
  final VoidCallback? onTap;

  const _ElderlyNavTile({
    required this.icon,
    required this.label,
    required this.sub,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () {},
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(.05),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                  color: color.withOpacity(.1),
                  borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 3),
                  Text(sub,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.chevron_left_rounded,
                color: Colors.grey.shade400, size: 26),
          ],
        ),
      ),
    );
  }
}
