import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/app_user.dart';
import '../../models/job_application.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';
import '../jobs/job_details_screen.dart';

/// طلباتي المقدمة — لباحث العمل
class MyApplicationsScreen extends StatelessWidget {
  final AppUser user;

  const MyApplicationsScreen({super.key, required this.user});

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
                  'طلباتي',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'تابع حالة طلباتك على الوظائف',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<JobApplication>>(
              stream: service.applicationsStream(workerId: user.uid),
              builder: (context, snap) {
                if (snap.hasError) {
                  return const ErrorView(message: 'حدث خطأ أثناء التحميل.');
                }
                if (!snap.hasData) return const LoadingView();

                final apps = snap.data!;
                if (apps.isEmpty) {
                  return const EmptyState(
                    icon: Icons.description_outlined,
                    title: 'لم تقدّم على أي وظيفة بعد',
                    subtitle: 'تصفّح تبويب «الوظائف» وقدّم على ما يناسب مهنتك.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  itemCount: apps.length,
                  itemBuilder: (context, i) {
                    final app = apps[i];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        title: Text(
                          app.jobTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Row(
                            children: [
                              StatusChip(
                                label:
                                    kAppStatusLabels[app.status] ?? app.status,
                                color: app.status == kAppAccepted
                                    ? AppColors.success
                                    : app.status == kAppRejected
                                        ? AppColors.danger
                                        : AppColors.warning,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                timeAgo(app.createdAt),
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.textGrey),
                              ),
                            ],
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                JobDetailsScreen(jobId: app.jobId, user: user),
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
    );
  }
}
