import 'package:characters/characters.dart';

/// نموذج المستخدم — سواء صاحب عمل أو باحث عن عمل
class AppUser {
  final String uid;
  final String name;
  final String role; // 'employer' | 'worker'
  final String phone;
  final String? profession; // للعامل فقط
  final String city;
  final String bio;
  final String? avatarUrl;
  final int ratingSum;
  final int ratingCount;
  final bool isAvailable;
  final DateTime? createdAt;

  const AppUser({
    required this.uid,
    required this.name,
    required this.role,
    this.phone = '',
    this.profession,
    this.city = '',
    this.bio = '',
    this.avatarUrl,
    this.ratingSum = 0,
    this.ratingCount = 0,
    this.isAvailable = true,
    this.createdAt,
  });

  bool get isWorker => role == 'worker';
  bool get isEmployer => role == 'employer';

  double get rating => ratingCount == 0 ? 0 : ratingSum / ratingCount;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '؟';
    if (parts.length == 1) return parts.first.characters.first;
    return '${parts.first.characters.first}${parts.last.characters.first}';
  }

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      name: (map['name'] ?? '') as String,
      role: (map['role'] ?? 'worker') as String,
      phone: (map['phone'] ?? '') as String,
      profession: map['profession'] as String?,
      city: (map['city'] ?? '') as String,
      bio: (map['bio'] ?? '') as String,
      avatarUrl: map['avatarUrl'] as String?,
      ratingSum: (map['ratingSum'] ?? 0) as int,
      ratingCount: (map['ratingCount'] ?? 0) as int,
      isAvailable: (map['isAvailable'] ?? true) as bool,
      createdAt: (map['createdAt'] as dynamic)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'role': role,
      'phone': phone,
      'profession': profession,
      'city': city,
      'bio': bio,
      'avatarUrl': avatarUrl,
      'ratingSum': ratingSum,
      'ratingCount': ratingCount,
      'isAvailable': isAvailable,
      'createdAt': createdAt, // يدعم Firestore التحويل التلقائي من DateTime
    };
  }
}
