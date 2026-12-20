import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import 'firestore_service.dart';

/// خدمة رفع الصور إلى Firebase Storage
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirestoreService _db = FirestoreService();

  /// يختار صورة من المعرض ويرفعها كصورة شخصية ثم يحفظ الرابط في الملف الشخصي
  Future<String?> pickAndUploadAvatar() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;

    final picker = ImagePicker();
    final x = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (x == null) return null;

    final ref = _storage.ref().child('avatars').child('$uid.jpg');
    await ref.putFile(File(x.path));
    final url = await ref.getDownloadURL();

    await _db.updateUser(uid, {'avatarUrl': url});
    return url;
  }
}
