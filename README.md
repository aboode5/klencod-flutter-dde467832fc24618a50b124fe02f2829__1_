# شغلني — Shaghelni 🇮🇶

منصة عراقية تربط **أصحاب الأعمال** الذين يبحثون عن عمال، بـ**الباحثين عن عمل** من أصحاب المهن.

مبني بتقنية **Flutter** مع خدمات **Firebase**: المصادقة (Auth)، قاعدة بيانات Firestore، والتخزين (Storage).

---

## ✨ المزايا

| للباحث عن عمل (العامل) | لصاحب العمل |
|---|---|
| إنشاء ملف مهني (مهنة، محافظة، نبذة، صورة) | إنشاء حساب باسم النشاط |
| تصفّح الوظائف مع بحث وفلاتر (مهنة + محافظة + كلمات) | تصفّح العمال مع فلاتر وبحث |
| التقديم على وظيفة مع رسالة تعريفية | نشر وظائف بأجرة (يومية/شهرية/عن المهمة) |
| متابعة حالة الطلبات (مقبول/مرفوض/قيد المراجعة) | إدارة المتقدمين: قبول وتعاقد أو رفض |
| محادثة مباشرة مع صاحب العمل | محادثة مباشرة مع العامل |
| تقييم صاحب العمل | تقييم العامل بنظام نجوم 1–5 |

مزايا عامة:
- واجهة عربية كاملة (RTL) بخط Cairo وتصميم Material 3 حديث.
- شاشة تعريف (Onboarding) عند أول تشغيل.
- مؤشر توفّر العامل، حساب متوسط التقييم تلقائيًا.
- إنهاء العمل من صاحب العمل (حالة الوظيفة: متاحة / تم التعاقد / منجزة).
- استعادة كلمة المرور عبر البريد.

---

## 📁 هيكل المشروع

```
lib/
├── main.dart                      # نقطة الدخول + بوابة المصادقة
├── firebase_options.dart          # إعدادات Firebase (يولّدها flutterfire configure)
├── core/constants.dart            # المهن، المحافظات، الحالات، أدوات مساعدة
├── theme/app_theme.dart           # الهوية البصرية والألوان
├── models/                        # نماذج البيانات
│   ├── app_user.dart
│   ├── job.dart
│   ├── job_application.dart
│   └── chat_models.dart
├── services/
│   ├── auth_service.dart          # المصادقة
│   ├── firestore_service.dart     # قاعدة البيانات (وظائف، طلبات، تقييمات، محادثات)
│   └── storage_service.dart       # رفع الصور الشخصية
├── widgets/ui.dart                # عناصر واجهة مشتركة
└── screens/
    ├── splash_screen.dart / onboarding_screen.dart
    ├── auth/                      # تسجيل الدخول + إنشاء الحساب
    ├── home_screen.dart           # تبويبات رئيسية حسب الدور
    ├── jobs/                      # تصفّح، تفاصيل، نشر، وظائفي
    ├── applications/              # طلباتي
    ├── workers/                   # تصفّح العمال + الملف الشخصي للتقييم
    ├── chat/                      # المحادثات
    └── profile/                   # الحساب + التعديل
```

---

## 🚀 خطوات التشغيل

### 1) المتطلبات
- Flutter SDK 3.x مثبّت (`flutter doctor`).
- حساب Firebase مجاني.

### 2) إنشاء مشروع Firebase
1. من [Firebase Console](https://console.firebase.google.com) أنشئ مشروعًا جديدًا.
2. أضف تطبيق **Android** (و/أو iOS) باسم الحزمة `com.example.shaghelni` (عدّلها لاحقًا حسب حاجتك).

### 3) ربط المشروع
من جذر هذا المشروع شغّل:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

اختر مشروعك والمنصات المطلوبة — سيتم توليد `lib/firebase_options.dart` تلقائيًا واستبدال الملف المؤقت، وستُحدَّث ملفات الأندرويد/iOS الأصلية.

ثم:

```bash
flutter pub get
```

### 4) تفعيل الخدمات في Firebase Console
1. **Authentication → Sign-in method →** فعّل **Email/Password**.
2. **Firestore Database →** أنشئ قاعدة بيانات (ابدأ بوضع الإنتاج ثم طبّق القواعد أدناه).
3. **Storage →** أنشئ حاوية تخزين.

### 5) قواعد الأمان (مهم جدًا)

الصق هذه القواعد في **Firestore → Rules**:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    match /users/{uid} {
      allow read: if request.auth != null;
      allow create, update: if request.auth != null && request.auth.uid == uid;

      // التقييمات: أي مسجل دخول يقيّم مرة واحدة
      match /ratings/{raterId} {
        allow create, update: if request.auth != null
          && request.auth.uid == raterId
          && request.resource.data.stars >= 1
          && request.resource.data.stars <= 5;
        allow read: if request.auth != null;
      }
    }

    match /jobs/{jobId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null
        && request.resource.data.employerId == request.auth.uid
        && request.resource.data.applicantsCount == 0
        && request.resource.data.status == 'open';
      // صاحب العمل فقط يعدّل أو يحذف وظيفته
      allow update, delete: if request.auth != null
        && resource.data.employerId == request.auth.uid;
    }

    match /applications/{appId} {
      // العامل يرى طلباته وصاحب العمل يرى طلبات وظيفته
      allow read: if request.auth != null
        && (resource.data.workerId == request.auth.uid
            || resource.data.employerId == request.auth.uid);
      // التقديم: العامل نيابة عن نفسه فقط
      allow create: if request.auth != null
        && request.resource.data.workerId == request.auth.uid
        && request.resource.data.status == 'pending';
      // قبول/رفض: صاحب العمل فقط، ولا يغيّر هوية المتقدم
      allow update: if request.auth != null
        && resource.data.employerId == request.auth.uid
        && request.resource.data.workerId == resource.data.workerId
        && request.resource.data.status in ['accepted', 'rejected', 'pending'];
    }

    function isChatMember(chatId) {
      return request.auth != null
        && request.auth.uid in chatId.split('__');
    }

    match /chats/{chatId} {
      allow read, create, update: if isChatMember(chatId);

      match /messages/{msgId} {
        allow read, create: if isChatMember(chatId)
          && request.resource.data.senderId == request.auth.uid;
        allow update, delete: if false; // الرسائل غير قابلة للتعديل
      }
    }
  }
}
```

والصق هذه في **Storage → Rules**:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /avatars/{uid}.jpg {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == uid
        && request.resource.size < 3 * 1024 * 1024
        && request.resource.contentType.matches('image/.*');
    }
  }
}
```

### 6) التشغيل

```bash
flutter run
```

> ملاحظة: لا يحتاج المشروع فهرسة مركّبة لأن الترتيب يُنفَّذ محليًا في التطبيق. لاحقًا عند تفعيل **App Check** سترتفع الحماية أكثر ضد إساءة الاستخدام.

---

## 🔐 الأمان المطبّق حاليًا

- المصادقة عبر Firebase Auth (بريد + كلمة مرور) مع رسائل خطأ عربية.
- قواعد أمان Firestore: كل مستخدم يعدّل ملفه فقط، صاحب العمل يدير وظائفه وطلباتها فقط، الرسائل تُكتب من مرسلها فقط ولا تُعدّل بعدها.
- حد حجم 3MB ونوع صورة فقط لرفع الصور.
- التقييم مرة واحدة لكل مستخدم وبنطاق 1–5 نجوم (مفروض من القواعد).

## 🔮 خطوات موصى بها للتوسع لاحقًا

- تسجيل الدخول برقم الهاتف (OTP) — مفيد جدًا للسوق العراقي.
- إشعارات FCM عند التقديم/القبول/الرسائل الجديدة.
- الإبلاغ عن إعلان أو مستخدم مخالف وحجبه من لوحة إدارة.
- التحقق من حسابات أصحاب الأعمال (توثيق الهوية) لرفع الثقة.
