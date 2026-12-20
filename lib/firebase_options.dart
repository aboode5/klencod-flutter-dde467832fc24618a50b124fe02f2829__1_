// ⚠️ ملف مؤقت — لا تحاول تشغيل التطبيق قبل استبداله.
// شغّل الأمر التالي من جذر المشروع لتوليد الملف الحقيقي:
//
//   dart pub global activate flutterfire_cli
//   flutterfire configure
//
// سيقوم FlutterFire CLI بإنشاء هذا الملف تلقائيًا بالمفاتيح الحقيقية
// الخاصة بمشروعك على Firebase.
//
// ملاحظة مهمة: أضف مفتاح SHA-1 / SHA-256 لتطبيق الأندرويد في إعدادات
// مشروع Firebase إذا كنت تنوي استخدام تسجيل الدخول برقم الهاتف لاحقًا.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'منصة ويندوز غير مدعومة حاليًا. أضف إعداداتها عبر flutterfire configure.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'منصة لينكس غير مدعومة حاليًا. أضف إعداداتها عبر flutterfire configure.',
        );
      default:
        throw UnsupportedError('منصة غير مدعومة.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'PASTE_YOUR_WEB_API_KEY',
    appId: 'PASTE_YOUR_WEB_APP_ID',
    messagingSenderId: 'PASTE_YOUR_SENDER_ID',
    projectId: 'PASTE_YOUR_PROJECT_ID',
    authDomain: 'PASTE_YOUR_PROJECT_ID.firebaseapp.com',
    storageBucket: 'PASTE_YOUR_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'PASTE_YOUR_ANDROID_API_KEY',
    appId: 'PASTE_YOUR_ANDROID_APP_ID',
    messagingSenderId: 'PASTE_YOUR_SENDER_ID',
    projectId: 'PASTE_YOUR_PROJECT_ID',
    storageBucket: 'PASTE_YOUR_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'PASTE_YOUR_IOS_API_KEY',
    appId: 'PASTE_YOUR_IOS_APP_ID',
    messagingSenderId: 'PASTE_YOUR_SENDER_ID',
    projectId: 'PASTE_YOUR_PROJECT_ID',
    storageBucket: 'PASTE_YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.example.shaghelni',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'PASTE_YOUR_MACOS_API_KEY',
    appId: 'PASTE_YOUR_MACOS_APP_ID',
    messagingSenderId: 'PASTE_YOUR_SENDER_ID',
    projectId: 'PASTE_YOUR_PROJECT_ID',
    storageBucket: 'PASTE_YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.example.shaghelni',
  );
}
