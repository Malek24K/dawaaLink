import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/app_settings.dart';
import 'core/errors.dart';
import 'core/helpers.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/empty_state.dart';
import 'core/widgets/loading_state.dart';
import 'features/auth/login_screen.dart';
import 'features/pharmacist/pharmacist_main_screen.dart';
import 'features/shell/shell.dart';
import 'firebase_options.dart';
import 'firebase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.load();
  runApp(const DawaaLinkApp());
}

class DawaaLinkApp extends StatefulWidget {
  const DawaaLinkApp({super.key});
  @override
  State<DawaaLinkApp> createState() => _DawaaLinkAppState();
}

class _DawaaLinkAppState extends State<DawaaLinkApp> {
  late Future<void> _initialization;
  final _navigatorKey = GlobalKey<NavigatorState>();

  Future<void> _initialize() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  }

  void _retryInitialization() {
    setState(() {
      _initialization = _initialize();
    });
  }

  @override
  void initState() {
    super.initState();
    _initialization = _initialize();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
    valueListenable: AppSettings.themeMode,
    builder: (_, mode, __) => MaterialApp(
      title: 'دواء لينك',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: FutureBuilder<void>(
        future: _initialization,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              body: SafeArea(
                child: EmptyState(
                  icon: Icons.cloud_off_outlined,
                  title: 'تعذّر بدء التطبيق',
                  message:
                  'تحقق من الاتصال وإعدادات Firebase الخاصة بهذه المنصة. لم تُحمّل أي بيانات تجريبية بديلة.',
                  actionLabel: 'إعادة المحاولة',
                  onAction: _retryInitialization,
                ),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(body: LoadingState());
          }
          return _AuthGate(navigatorKey: _navigatorKey);
        },
      ),
    ),
  );
}

class _AuthGate extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  const _AuthGate({required this.navigatorKey});
  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  late final Stream<User?> _authStream;
  StreamSubscription<User?>? _navigationSubscription;
  String? _lastUserId;

  @override
  void initState() {
    super.initState();
    _lastUserId = FirebaseService.userId;
    _authStream = FirebaseService.authStateChanges().asBroadcastStream(
      onCancel: (subscription) {
        subscription.cancel();
      },
    );
    _navigationSubscription = _authStream.listen(
          (user) {
        if (_lastUserId == user?.uid) return;
        _lastUserId = user?.uid;
        final expectedUid = user?.uid;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && FirebaseService.userId == expectedUid) {
            widget.navigatorKey.currentState
                ?.popUntil((route) => route.isFirst);
          }
        });
      },
      onError: (Object error, StackTrace stack) {
        // The StreamBuilder below presents this error; this listener only owns navigation.
      },
    );
  }

  @override
  void dispose() {
    _navigationSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: FirebaseService.authOperationInProgress,
    builder: (context, busy, _) => StreamBuilder<User?>(
      stream: _authStream,
      builder: (context, snapshot) {
        // Keep the form mounted while registration owns the auth transition.
        if (busy) return const LoginScreen();
        if (snapshot.hasError) {
          return Scaffold(
            body: EmptyState(
              title: 'تعذّر التحقق من الجلسة',
              message: friendlyError(snapshot.error),
              actionLabel: 'تسجيل الخروج',
              onAction: () => signOutAndResetNavigation(context),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: LoadingState());
        }
        if (snapshot.data == null || !FirebaseService.isLoggedIn) {
          return const LoginScreen();
        }
        return _UserGate(key: ValueKey(snapshot.data!.uid));
      },
    ),
  );
}

class _UserGate extends StatefulWidget {
  const _UserGate({super.key});
  @override
  State<_UserGate> createState() => _UserGateState();
}

class _UserGateState extends State<_UserGate> {
  late Future<String?> _pharmacyId;

  void _retryLoadPharmacy() {
    setState(() {
      _pharmacyId = FirebaseService.getCurrentPharmacistPharmacyId();
    });
  }

  @override
  void initState() {
    super.initState();
    _pharmacyId = FirebaseService.getCurrentPharmacistPharmacyId();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
    future: _pharmacyId,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('التحقق من الحساب'),
            actions: [
              IconButton(
                tooltip: 'تسجيل الخروج',
                onPressed: () => signOutAndResetNavigation(context),
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: EmptyState(
            title: 'تعذّر تحميل بيانات الحساب',
            message: friendlyError(snapshot.error),
            actionLabel: 'إعادة المحاولة',
            onAction: _retryLoadPharmacy,
          ),
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: LoadingState());
      }
      // Actual ownership determines navigation. Authorization still belongs on the server.
      return snapshot.data == null
          ? const AdvancedModeShell()
          : PharmacistMainScreen(pharmacyId: snapshot.data!);
    },
  );
}