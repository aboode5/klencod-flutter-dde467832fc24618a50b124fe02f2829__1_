import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

/// خدمة المصادقة — تسجيل الدخول والخروج وإنشاء الحسابات
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  /// إنشاء حساب جديد + حفظ بطاقة المستخدم في Firestore
  Future<User?> register({
    required String email,
    required String password,
    required String name,
    required String role,
    String phone = '',
    String? profession,
    String city = '',
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = cred.user!.uid;

    final user = AppUser(
      uid: uid,
      name: name.trim(),
      role: role,
      phone: phone.trim(),
      profession: profession,
      city: city,
      createdAt: DateTime.now(),
    );

    await _db.collection('users').doc(uid).set(user.toMap());
    return cred.user;
  }

  Future<User?> login({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return cred.user;
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  /// ترجمة أخطاء Firebase إلى رسائل عربية واضحة
  static String arabicError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'صيغة البريد الإلكتروني غير صحيحة.';
        case 'user-not-found':
          return 'لا يوجد حساب بهذا البريد الإلكتروني.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
        case 'email-already-in-use':
          return 'هذا البريد الإلكتروني مستخدم مسبقًا.';
        case 'weak-password':
          return 'كلمة المرور ضعيفة، استخدم 6 أحرف أو أكثر.';
        case 'too-many-requests':
          return 'محاولات كثيرة، انتظر قليلًا ثم أعد المحاولة.';
        case 'network-request-failed':
          return 'تحقق من اتصالك بالإنترنت.';
        default:
          return 'حدث خطأ: ${e.message ?? e.code}';
      }
    }
    return 'حدث خطأ غير متوقع، حاول مرة أخرى.';
  }
}
