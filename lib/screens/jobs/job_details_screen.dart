import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/app_user.dart';
import '../../models/job.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';

/// تفاصيل وظيفة — للعامل (تقديم) ولصاحب العمل (إدارة المتقدمين)
class JobDetailsScreen extends StatefulWidget {
  final String jobId;
  final AppUser user;

  const JobDetailsScreen({super.key, required this.jobId, required this.user});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  final FirestoreService _service = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Job?>(
      stream: _service.jobStream(widget.jobId),
      builder: (context, snap) {
        if (!snap.hasData) return const Scaffold(body: LoadingView());
        final job = snap.data;
        if (job == null) {
          return const Scaffold(
            body: EmptyState(icon: Icons.delete_outline, title: 'هذه الوظيفة غير متوفرة'),
          );
        }

        final isOwner = widget.user.uid == job.employerId;

        return Scaffold(
          appBar: AppBar(
            title: const Text('تفاصيل الوظيفة'),
            actions: [
              if (isOwner)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'حذف الوظيفة',
                  onPressed: () => _confirmDelete(job),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _headerCard(job),
              const SizedBox(height: 16),
              _descriptionCard(job),
              const SizedBox(height: 16),
              _employerCard(job),
              if (isOwner) ...[
                const SizedBox(height: 16),
                _applicantsSection(job),
              ],
              const SizedBox(height: 24),
            ],
          ),
          bottomNavigationBar:
              (!isOwner && job.status == kJobOpen) ? _applyBar(job) : null,
        );
      },
    );
  }

  // ---------- الأقسام ----------

  Widget _headerCard(Job job) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  professionIcon(job.profession),
                  color: AppColors.accent,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  job.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              StatusChip(
                label: kJobStatusLabels[job.status] ?? job.status,
                color: job.status == kJobOpen
                    ? AppColors.success
                    : job.status == kJobAssigned
                        ? AppColors.warning
                        : AppColors.info,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              InfoChip(
                icon: Icons.payments_outlined,
                label: formatSalary(job.salary, job.salaryType),
                color: Colors.white,
              ),
              InfoChip(
                icon: Icons.construction,
                label: job.profession,
                color: Colors.white,
              ),
              InfoChip(
                icon: Icons.location_on_outlined,
                label: job.city,
                color: Colors.white,
              ),
              InfoChip(
                icon: Icons.people_outline,
                label: '${job.applicantsCount} متقدم',
                color: Colors.white,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _descriptionCard(Job job) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'وصف العمل',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              job.description,
              style: const TextStyle(
                fontSize: 14.5,
                height: 1.8,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _employerCard(Job job) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.primaryLight,
          child: Icon(Icons.storefront_rounded, color: AppColors.primary),
        ),
        title: Text(
          job.employerName,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: const Text('صاحب العمل'),
        trailing: const Icon(Icons.chevron_left),
      ),
    );
  }

  Widget _applicantsSection(Job job) {
    return StreamBuilder(
      stream: _service.applicationsStream(jobId: job.id),
      builder: (context, snap) {
        if (!snap.hasData) return const LoadingView();
        final apps = snap.data!;
        if (apps.isEmpty) {
          return const EmptyState(
            icon: Icons.inbox_outlined,
            title: 'لا توجد طلبات بعد',
            subtitle: 'سيظهر هنا العمال المتقدمون على وظيفتك.',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Text(
                'المتقدمون (${apps.length})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            for (final app in apps)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const UserAvatar(
                              initials: 'ع', radius: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  app.workerName,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '${app.workerProfession ?? 'عامل'} • ${app.workerCity}',
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.textGrey),
                                ),
                              ],
                            ),
                          ),
                          StatusChip(
                            label: kAppStatusLabels[app.status] ?? app.status,
                            color: app.status == kAppAccepted
                                ? AppColors.success
                                : app.status == kAppRejected
                                    ? AppColors.danger
                                    : AppColors.warning,
                          ),
                        ],
                      ),
                      if (app.message.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            app.message,
                            style: const TextStyle(fontSize: 13, height: 1.6),
                          ),
                        ),
                      ],
                      if (app.status == kAppPending) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _reject(app.id),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.danger,
                                  side: const BorderSide(color: AppColors.danger),
                                ),
                                child: const Text('رفض'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _accept(app),
                                child: const Text('قبول وتعاقد'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _applyBar(Job job) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: AppButton(
          label: 'قدّم على هذه الوظيفة',
          icon: Icons.send_rounded,
          onPressed: () => _showApplyDialog(job),
        ),
      ),
    );
  }

  // ---------- الإجراءات ----------

  Future<void> _showApplyDialog(Job job) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('التقديم على الوظيفة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('«${job.title}»',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'رسالة قصيرة لصاحب العمل (اختياري)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('إرسال الطلب'),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;
    try {
      await _service.applyToJob(job: job, worker: widget.user, message: controller.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إرسال طلبك بنجاح ✅')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> _accept(JobApplication app) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('قبول الطلب'),
        content: Text(
            'سيتم التعاقد مع ${app.workerName} على «${app.jobTitle}». هل أنت متأكد؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('قبول')),
        ],
      ),
    );
    if (ok == true) await _service.acceptApplication(app);
  }

  Future<void> _reject(String appId) async {
    await _service.rejectApplication(appId);
  }

  Future<void> _confirmDelete(Job job) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الوظيفة'),
        content: const Text('سيتم حذف الوظيفة وكل طلباتها. هل أنت متأكد؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await _service.deleteJob(job.id);
      Navigator.pop(context);
    }
  }
}
