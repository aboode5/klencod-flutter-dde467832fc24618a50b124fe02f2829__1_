import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/app_user.dart';
import '../../services/firestore_service.dart';
import '../../widgets/ui.dart';

/// نشر وظيفة جديدة — لصاحب العمل
class PostJobScreen extends StatefulWidget {
  final AppUser user;

  const PostJobScreen({super.key, required this.user});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _salary = TextEditingController();

  String? _profession;
  String? _city;
  String _salaryType = kSalaryTypes.first;
  bool _loading = false;

  final FirestoreService _service = FirestoreService();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_profession == null || _city == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر المهنة والمحافظة.')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await _service.postJob(
        employer: widget.user,
        title: _title.text,
        description: _description.text,
        profession: _profession!,
        city: _city!,
        salary: num.tryParse(_salary.text.trim()) ?? 0,
        salaryType: _salaryType,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم نشر الوظيفة بنجاح ✅')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر نشر الوظيفة، حاول مجددًا.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('نشر وظيفة')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppTextField(
              controller: _title,
              label: 'عنوان العمل',
              hint: 'مثال: أحتاج بنّاء لغرفة سكنية',
              prefixIcon: Icons.title_rounded,
              validator: (v) => (v == null || v.trim().length < 5)
                  ? 'اكتب عنوانًا واضحًا (5 أحرف على الأقل)'
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _profession,
              decoration: const InputDecoration(
                labelText: 'المهنة المطلوبة',
                prefixIcon: Icon(Icons.construction),
              ),
              items: kProfessions
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => _profession = v),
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

            // الأجرة + نوعها
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _salary,
                    label: 'الأجرة (دينار عراقي)',
                    prefixIcon: Icons.payments_outlined,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = num.tryParse(v ?? '');
                      if (n == null || n <= 0) return 'أدخل أجرة صحيحة';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _salaryType,
                    decoration: const InputDecoration(labelText: 'نوع الأجرة'),
                    items: kSalaryTypes
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) => setState(() => _salaryType = v ?? 'يومي'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _description,
              label: 'وصف العمل',
              hint: 'اذكر تفاصيل الشغل: الموقع، المدة، المواد، أي شروط…',
              prefixIcon: Icons.notes_rounded,
              maxLines: 5,
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'اكتب وصفًا واضحًا (10 أحرف على الأقل)'
                  : null,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'نشر الوظيفة',
              icon: Icons.publish_rounded,
              loading: _loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
