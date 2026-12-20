import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'models/app_user.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ShaghelniApp());
}

class ShaghelniApp extends StatelessWidget {
  const ShaghelniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'شغلني',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const RootGate(),
    );
  }
}

/// البوابة الجذرية: تُهيّئ Firebase وتحدد أول شاشة (تعريف / تسجيل دخول / الرئيسية)
class RootGate extends StatefulWidget {
  const RootGate({super.key});

  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> {
  bool _ready = false;
  String? _error;
  bool _showOnboarding = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _showOnboarding = !(prefs.getBool('onboarding_seen') ?? false);
        _ready = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error =
            'تعذّر الاتصال بخدمات Firebase.\nتأكد من تشغيل الأمر\nflutterfire configure\nلإنشاء ملف firebase_options.dart بالمفاتيح الصحيحة.';
        _ready = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SplashScreen();

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline,
                    size: 56, color: AppColors.danger),
                const SizedBox(height: 16),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(height: 1.7),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_showOnboarding) {
      return OnboardingScreen(
        onDone: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('onboarding_seen', true);
          if (mounted) setState(() => _showOnboarding = false);
        },
      );
    }

    return const _AuthGate();
  }
}

/// ترجمة حالة تسجيل الدخول إلى الشاشة المناسبة
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return StreamBuilder<User?>(
      stream: auth.authStateChanges,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }
        final user = snap.data;
        if (user == null) return const LoginScreen();
        return FutureBuilder<AppUser?>(
          future: FirestoreService().getUser(user.uid),
          builder: (context, userSnap) {
            if (userSnap.connectionState == ConnectionState.waiting) {
              return const SplashScreen();
            }
            final appUser = userSnap.data;
            if (appUser == null) {
              // حساب بدون ملف في Firestore (حُذف مثلاً) — تسجيل خروج
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('لم يتم العثور على ملفك الشخصي.'),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => auth.logout(),
                        child: const Text('تسجيل الخروج'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return HomeScreen(user: appUser);
          },
        );
      },
    );
  }
}