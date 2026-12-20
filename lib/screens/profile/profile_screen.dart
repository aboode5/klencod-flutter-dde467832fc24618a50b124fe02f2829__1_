import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';
import 'edit_profile_screen.dart';

/// صفحة الحساب الشخصي
class ProfileScreen extends StatelessWidget {
  final AppUser user;

  const ProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // الهيدر
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 24, 20, 28),
            decoration: const BoxDecoration(
              gradient: AppColors.headerGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              children: [
                UserAvatar(url: user.avatarUrl, initials: user.initials, radius: 42),
                const SizedBox(height: 12),
                Text(
                  user.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                InfoChip(
                  icon: user.isWorker
                      ? Icons.handyman_rounded
                      : Icons.storefront_rounded,
                  label: user.isWorker
                      ? (user.profession ?? 'باحث عن عمل')
                      : 'صاحب عمل',
                  color: AppColors.accent,
                ),
                if (user.isWorker) ...[
                  const SizedBox(height: 10),
                  RatingStars(
                      rating: user.rating, count: user.ratingCount, size: 15),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // إحصائيات سريعة
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _StatsRow(user: user),
          ),
          const SizedBox(height: 16),

          // خيارات
          _OptionTile(
            icon: Icons.edit_outlined,
            title: 'تعديل الملف الشخصي',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => EditProfileScreen(user: user)),
            ),
          ),
          _OptionTile(
            icon: Icons.info_outline,
            title: 'عن تطبيق شغلني',
            onTap: () => showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('شغلني'),
                content: const Text(
                  'شغلني — منصة عراقية تربط أصحاب الأعمال بالعمال وأصحاب المهن.\n\n'
                  'الإصدار 1.0.0\nصُنع لأهل العراق 🇮🇶',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('إغلاق'),
                  ),
                ],
              ),
            ),
          ),
          _OptionTile(
            icon: Icons.logout_rounded,
            title: 'تسجيل الخروج',
            color: AppColors.danger,
            onTap: () => _confirmLogout(context),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('خروج'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await AuthService().logout();
    }
  }
}

class _StatsRow extends StatelessWidget {
  final AppUser user;
  const _StatsRow({required this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.location_city_rounded,
            label: 'المحافظة',
            value: user.city.isEmpty ? 'غير محددة' : user.city,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.phone_rounded,
            label: 'الهاتف',
            value: user.phone.isEmpty ? 'غير متوفر' : user.phone,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: user.isWorker
                ? Icons.verified_outlined
                : Icons.work_history_rounded,
            label: 'الحالة',
            value: user.isWorker
                ? (user.isAvailable ? 'متاح للعمل' : 'مشغول')
                : 'صاحب عمل',
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;

  const _OptionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: (color ?? AppColors.primary).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color ?? AppColors.primary, size: 21),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: color ?? AppColors.textDark,
          ),
        ),
        trailing: const Icon(Icons.chevron_left),
        onTap: onTap,
      ),
    );
  }
}
