import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  String _role = 'worker'; // worker | employer
  String? _profession;
  String? _city;
  bool _loading = false;
  bool _obscure = true;

  final AuthService _auth = AuthService();

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (_city == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر محافظتك.')),
      );
      return;
    }
    if (_role == 'worker' && _profession == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر مهنتك.')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await _auth.register(
        email: _email.text,
        password: _password.text,
        name: _name.text,
        role: _role,
        phone: _phone.text,
        profession: _role == 'worker' ? _profession : null,
        city: _city!,
      );
      // سيتم توجيه المستخدم تلقائيًا بعد نجاح التسجيل عبر AuthGate
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AuthService.arabicError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حساب جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // اختيار الدور
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ما نوع حسابك؟',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _RoleCard(
                              icon: Icons.handyman_rounded,
                              title: 'باحث عن عمل',
                              subtitle: 'أبحث عن وظيفة',
                              selected: _role == 'worker',
                              onTap: () => setState(() => _role = 'worker'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _RoleCard(
                              icon: Icons.storefront_rounded,
                              title: 'صاحب عمل',
                              subtitle: 'أبحث عن عمال',
                              selected: _role == 'employer',
                              onTap: () => setState(() => _role = 'employer'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _name,
                label: 'الاسم الكامل',
                prefixIcon: Icons.person_outline,
                validator: (v) => (v == null || v.trim().length < 3)
                    ? 'أدخل اسمك الكامل'
                    : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _phone,
                label: 'رقم الهاتف',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                hint: '07XX XXX XXXX',
                validator: (v) =>
                    (v == null || v.trim().length < 10) ? 'أدخل رقم هاتف صحيح' : null,
              ),
              const SizedBox(height: 16),

              // المحافظة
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

              // المهنة — للعامل فقط
              if (_role == 'worker') ...[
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
              ],

              AppTextField(
                controller: _email,
                label: 'البريد الإلكتروني',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) =>
                    (v == null || !v.contains('@')) ? 'أدخل بريدًا صحيحًا' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _password,
                label: 'كلمة المرور',
                prefixIcon: Icons.lock_outline,
                obscure: _obscure,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
                validator: (v) => (v == null || v.length < 6)
                    ? 'كلمة المرور 6 أحرف على الأقل'
                    : null,
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'إنشاء الحساب',
                loading: _loading,
                onPressed: _register,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('لديك حساب؟'),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'سجّل دخولك',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 34,
              color: selected ? AppColors.primary : AppColors.textGrey,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.primary : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey),
            ),
          ],
        ),
      ),
    );
  }
}
