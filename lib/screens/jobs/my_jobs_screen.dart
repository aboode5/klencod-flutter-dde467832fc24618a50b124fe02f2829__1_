import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/app_user.dart';
import '../../models/job.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';
import 'job_details_screen.dart';
import 'post_job_screen.dart';

/// وظائفي المنشورة — لصاحب العمل
class MyJobsScreen extends StatelessWidget {
  final AppUser user;

  const MyJobsScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 16, 20, 20),
            decoration: const BoxDecoration(
              gradient: AppColors.headerGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'وظائفي',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'تابع وظائفك المنشورة والمتقدمين عليها',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Job>>(
              stream: service.jobsStream(employerId: user.uid),
              builder: (context, snap) {
                if (snap.hasError) {
                  return const ErrorView(message: 'حدث خطأ أثناء التحميل.');
                }
                if (!snap.hasData) return const LoadingView();

                final jobs = snap.data!;
                if (jobs.isEmpty) {
                  return EmptyState(
                    icon: Icons.work_off_outlined,
                    title: 'لم تنشر أي وظيفة بعد',
                    subtitle: 'اضغط زر (+) لنشر أول طلب عمل لك.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  itemCount: jobs.length,
                  itemBuilder: (context, i) {
                    final job = jobs[i];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            professionIcon(job.profession),
                            color: AppColors.primary,
                          ),
                        ),
                        title: Text(
                          job.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Row(
                            children: [
                              StatusChip(
                                label: kJobStatusLabels[job.status] ?? job.status,
                                color: job.status == kJobOpen
                                    ? AppColors.success
                                    : job.status == kJobAssigned
                                        ? AppColors.warning
                                        : AppColors.info,
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.people_outline,
                                  size: 14, color: AppColors.textGrey),
                              const SizedBox(width: 4),
                              Text(
                                '${job.applicantsCount}',
                                style: const TextStyle(
                                    fontSize: 12.5, color: AppColors.textGrey),
                              ),
                            ],
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                JobDetailsScreen(jobId: job.id, user: user),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.primaryDark,
        icon: const Icon(Icons.add),
        label: const Text('نشر وظيفة',
            style: TextStyle(fontWeight: FontWeight.w700)),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PostJobScreen(user: user)),
        ),
      ),
    );
  }
}
