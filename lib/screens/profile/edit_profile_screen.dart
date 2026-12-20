import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/app_user.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/ui.dart';

/// تعديل الملف الشخصي
class EditProfileScreen extends StatefulWidget {
  final AppUser user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name =
      TextEditingController(text: widget.user.name);
  late final TextEditingController _phone =
      TextEditingController(text: widget.user.phone);
  late final TextEditingController _bio =
      TextEditingController(text: widget.user.bio);

  String? _city = widget.user.city.isEmpty ? null : widget.user.city;
  String? _profession = widget.user.profession;
  bool? _available = widget.user.isAvailable;

  bool _uploadingAvatar = false;
  bool _loading = false;

  final FirestoreService _db = FirestoreService();
  final StorageService _storage = StorageService();

  Future<void> _uploadAvatar() async {
    setState(() => _uploadingAvatar = true);
    try {
      await _storage.pickAndUploadAvatar();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر رفع الصورة، حاول مجددًا.')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل اسمًا صحيحًا.')),
      );
      return;
    }
    if (_city == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر محافظتك.')),
      );
      return;
    }
    if (widget.user.isWorker && _profession == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر مهنتك.')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final data = <String, dynamic>{
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'bio': _bio.text.trim(),
        'city': _city,
      };
      if (widget.user.isWorker) {
        data['profession'] = _profession;
        data['isAvailable'] = _available ?? true;
      }
      await _db.updateUser(widget.user.uid, data);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ التغييرات ✅')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر الحفظ، حاول مجددًا.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تعديل الملف الشخصي')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // الصورة الشخصية
          Center(
            child: Stack(
              children: [
                UserAvatar(
                  url: widget.user.avatarUrl,
                  initials: widget.user.initials,
                  radius: 46,
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: GestureDetector(
                    onTap: _uploadingAvatar ? null : _uploadAvatar,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: _uploadingAvatar
                          ? const Padding(
                              padding: EdgeInsets.all(8),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.camera_alt_rounded,
                              size: 17, color: AppColors.primaryDark),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          AppTextField(
            controller: _name,
            label: 'الاسم الكامل',
            prefixIcon: Icons.person_outline,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _phone,
            label: 'رقم الهاتف',
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _city,
            decoration: const InputDecoration(
              labelText: 'المحافظة',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
            items: kCities
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => _city = v),
          ),
          const SizedBox(height: 16),

          if (widget.user.isWorker) ...[
            DropdownButtonFormField<String>(
              value: _profession,
              decoration: const InputDecoration(
                labelText: 'المهنة',
                prefixIcon: Icon(Icons.construction),
              ),
              items: kProfessions
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => _profession = v),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              value: _available ?? true,
              onChanged: (v) => setState(() => _available = v),
              activeColor: AppColors.primary,
              contentPadding: EdgeInsets.zero,
              title: const Text('متاح للعمل حاليًا',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text(
                  'سيظهر لصاحب العمل أنك جاهز لقبول العروض',
                  style: TextStyle(fontSize: 12.5)),
            ),
            const SizedBox(height: 8),
          ],

          AppTextField(
            controller: _bio,
            label: 'نبذة عنك',
            hint: widget.user.isWorker
                ? 'اذكر خبراتك ونوع الشغل الذي تجيده…'
                : 'اذكر نشاط عملك أو شركتك…',
            prefixIcon: Icons.notes_rounded,
            maxLines: 4,
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'حفظ التغييرات',
            icon: Icons.save_outlined,
            loading: _loading,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
