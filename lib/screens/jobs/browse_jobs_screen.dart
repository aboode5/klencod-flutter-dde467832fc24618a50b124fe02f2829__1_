import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/app_user.dart';
import '../../models/job.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';
import 'job_details_screen.dart';

/// شاشة تصفّح الوظائف المتاحة — لباحثي العمل
class BrowseJobsScreen extends StatefulWidget {
  final AppUser user;

  const BrowseJobsScreen({super.key, required this.user});

  @override
  State<BrowseJobsScreen> createState() => _BrowseJobsScreenState();
}

class _BrowseJobsScreenState extends State<BrowseJobsScreen> {
  String _search = '';
  String? _city;
  String? _profession;
  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Column(
      children: [
        // الهيدر
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 20),
          decoration: const BoxDecoration(
            gradient: AppColors.headerGradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'شغلني',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  InfoChip(
                    icon: Icons.location_on_outlined,
                    label: widget.user.city.isEmpty ? 'العراق' : widget.user.city,
                    color: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'أهلًا ${widget.user.name.split(' ').first} 👋',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _search = v.trim()),
                decoration: InputDecoration(
                  hintText: 'ابحث عن وظيفة…',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),

        // فلاتر المهنة والمحافظة
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: CityFilterBar(
                  selected: _city,
                  onChanged: (v) => setState(() => _city = v),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            children: [
              _ProfessionChip(
                label: 'الكل',
                selected: _profession == null,
                onTap: () => setState(() => _profession = null),
              ),
              for (final p in kProfessions)
                _ProfessionChip(
                  label: p,
                  selected: _profession == p,
                  onTap: () =>
                      setState(() => _profession = _profession == p ? null : p),
                ),
            ],
          ),
        ),

        // قائمة الوظائف
        Expanded(
          child: StreamBuilder<List<Job>>(
            stream: service.jobsStream(
              profession: _profession,
              city: _city,
            ),
            builder: (context, snap) {
              if (snap.hasError) {
                return const ErrorView(message: 'حدث خطأ أثناء تحميل الوظائف.');
              }
              if (!snap.hasData) return const LoadingView();

              var jobs = snap.data!
                  .where((j) => j.status == kJobOpen)
                  .where((j) =>
                      _search.isEmpty ||
                      j.title.contains(_search) ||
                      j.description.contains(_search) ||
                      j.profession.contains(_search))
                  .toList();

              if (jobs.isEmpty) {
                return const EmptyState(
                  icon: Icons.work_off_outlined,
                  title: 'لا توجد وظائف مطابقة',
                  subtitle: 'جرّب تغيير الفلاتر أو عد لاحقًا، تُنشر وظائف جديدة يوميًا.',
                );
              }

              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {},
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  itemCount: jobs.length,
                  itemBuilder: (context, i) => JobCard(
                    job: jobs[i],
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            JobDetailsScreen(jobId: jobs[i].id, user: widget.user),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ProfessionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ProfessionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label != 'الكل') ...[
                Icon(
                  professionIcon(label),
                  size: 15,
                  color: selected ? Colors.white : AppColors.textGrey,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// بطاقة عرض وظيفة
class JobCard extends StatelessWidget {
  final Job job;
  final VoidCallback onTap;

  const JobCard({super.key, required this.job, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      professionIcon(job.profession),
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          job.profession,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    timeAgo(job.createdAt),
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textGrey),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  InfoChip(
                    icon: Icons.payments_outlined,
                    label: formatSalary(job.salary, job.salaryType),
                  ),
                  const SizedBox(width: 8),
                  InfoChip(
                    icon: Icons.location_on_outlined,
                    label: job.city,
                    color: AppColors.info,
                  ),
                  const Spacer(),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.people_outline,
                          size: 15, color: AppColors.textGrey),
                      const SizedBox(width: 4),
                      Text(
                        '${job.applicantsCount} متقدم',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textGrey),
                      ),
                    ],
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
