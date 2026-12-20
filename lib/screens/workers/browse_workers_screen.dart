import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/app_user.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';
import 'worker_profile_screen.dart';

/// تصفّح العمال — لصاحب العمل
class BrowseWorkersScreen extends StatefulWidget {
  final AppUser user;

  const BrowseWorkersScreen({super.key, required this.user});

  @override
  State<BrowseWorkersScreen> createState() => _BrowseWorkersScreenState();
}

class _BrowseWorkersScreenState extends State<BrowseWorkersScreen> {
  String _search = '';
  String? _city;
  String? _profession;

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
              20, MediaQuery.of(context).padding.top + 16, 20, 20),
          decoration: const BoxDecoration(
            gradient: AppColors.headerGradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'شغلني',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'أهلًا ${widget.user.name.split(' ').first} 👋',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (v) => setState(() => _search = v.trim()),
                decoration: InputDecoration(
                  hintText: 'ابحث باسم عامل أو مهنة…',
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

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: CityFilterBar(
            selected: _city,
            onChanged: (v) => setState(() => _city = v),
          ),
        ),
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            children: [
              _Chip(
                label: 'الكل',
                selected: _profession == null,
                onTap: () => setState(() => _profession = null),
              ),
              for (final p in kProfessions)
                _Chip(
                  label: p,
                  selected: _profession == p,
                  onTap: () =>
                      setState(() => _profession = _profession == p ? null : p),
                ),
            ],
          ),
        ),

        Expanded(
          child: StreamBuilder<List<AppUser>>(
            stream: _workersStream(service),
            builder: (context, snap) {
              if (snap.hasError) {
                return const ErrorView(message: 'حدث خطأ أثناء تحميل العمال.');
              }
              if (!snap.hasData) return const LoadingView();

              var workers = snap.data!
                  .where((w) =>
                      _search.isEmpty ||
                      w.name.contains(_search) ||
                      (w.profession ?? '').contains(_search))
                  .toList();

              if (workers.isEmpty) {
                return const EmptyState(
                  icon: Icons.person_search_rounded,
                  title: 'لا يوجد عمال مطابقون',
                  subtitle: 'جرّب تغيير الفلاتر أو عد لاحقًا.',
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 24),
                itemCount: workers.length,
                itemBuilder: (context, i) =>
                    _WorkerCard(worker: workers[i], onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => WorkerProfileScreen(
                        workerId: workers[i].uid,
                        viewer: widget.user,
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ],
    );
  }

  Stream<List<AppUser>> _workersStream(FirestoreService service) {
    return service.workersStream(profession: _profession, city: _city);
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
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

/// بطاقة عرض عامل
class _WorkerCard extends StatelessWidget {
  final AppUser worker;
  final VoidCallback onTap;

  const _WorkerCard({required this.worker, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              UserAvatar(url: worker.avatarUrl, initials: worker.initials, radius: 27),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            worker.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (worker.isAvailable)
                          const InfoChip(
                              icon: Icons.check_circle_outline,
                              label: 'متاح',
                              color: AppColors.success),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      worker.profession ?? 'عامل',
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.primary,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        RatingStars(rating: worker.rating, count: worker.ratingCount, size: 14),
                        const Spacer(),
                        Icon(Icons.location_on_outlined,
                            size: 13, color: AppColors.textGrey),
                        Text(
                          worker.city,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textGrey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
