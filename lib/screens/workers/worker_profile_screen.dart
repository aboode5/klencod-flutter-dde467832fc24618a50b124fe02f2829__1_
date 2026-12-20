import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/app_user.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';
import '../chat/chat_screen.dart';

/// الملف الشخصي لعامل — يعرضه صاحب العمل ويمكنه التواصل والتقييم
class WorkerProfileScreen extends StatefulWidget {
  final String workerId;
  final AppUser viewer;

  const WorkerProfileScreen({
    super.key,
    required this.workerId,
    required this.viewer,
  });

  @override
  State<WorkerProfileScreen> createState() => _WorkerProfileScreenState();
}

class _WorkerProfileScreenState extends State<WorkerProfileScreen> {
  final FirestoreService _service = FirestoreService();
  int _myStars = 0;
  bool? _alreadyRated;

  @override
  void initState() {
    super.initState();
    _service
        .hasRated(workerId: widget.workerId, raterId: widget.viewer.uid)
        .then((v) {
      if (mounted) setState(() => _alreadyRated = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<AppUser?>(
        stream: _service.userStream(widget.workerId),
        builder: (context, snap) {
          if (!snap.hasData) return const LoadingView();
          final w = snap.data;
          if (w == null) {
            return const Scaffold(
              body: EmptyState(icon: Icons.person_off_outlined, title: 'الملف غير موجود'),
            );
          }

          return Column(
            children: [
              // الهيدر
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                    20, MediaQuery.of(context).padding.top + 24, 20, 24),
                decoration: const BoxDecoration(
                  gradient: AppColors.headerGradient,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(32)),
                ),
                child: Column(
                  children: [
                    UserAvatar(url: w.avatarUrl, initials: w.initials, radius: 42),
                    const SizedBox(height: 12),
                    Text(
                      w.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      w.profession ?? 'عامل',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        RatingStars(
                            rating: w.rating, count: w.ratingCount, size: 16),
                        const SizedBox(width: 8),
                        InfoChip(
                          icon: Icons.location_on_outlined,
                          label: w.city,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // نبذة
                    if (w.bio.isNotEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('نبذة',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 8),
                              Text(
                                w.bio,
                                style: const TextStyle(
                                    fontSize: 14.5, height: 1.8),
                              ),
                            ],
                          ),
                        ),
                      ),

                    const SizedBox(height: 8),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.phone_outlined,
                                color: AppColors.primary),
                            title: const Text('رقم الهاتف'),
                            subtitle: Text(w.phone.isEmpty ? 'غير متوفر' : w.phone),
                          ),
                          const Divider(height: 1, indent: 16, endIndent: 16),
                          ListTile(
                            leading: const Icon(Icons.verified_outlined,
                                color: AppColors.primary),
                            title: const Text('الحالة'),
                            subtitle: Text(w.isAvailable
                                ? 'متاح للعمل حاليًا'
                                : 'غير متاح حاليًا'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // التقييم
                    if (_alreadyRated != true) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('قيّم هذا العامل',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(5, (i) {
                                  final stars = i + 1;
                                  return IconButton(
                                    icon: Icon(
                                      stars <= _myStars
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: const Color(0xFFF5A623),
                                      size: 34,
                                    ),
                                    onPressed: () =>
                                        setState(() => _myStars = stars),
                                  );
                                }),
                              ),
                              const SizedBox(height: 8),
                              AppButton(
                                label: 'إرسال التقييم',
                                onPressed: _myStars == 0 ? null : _submitRating,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: AppButton(
            label: 'مراسلة العامل',
            icon: Icons.chat_rounded,
            onPressed: _openChat,
          ),
        ),
      ),
    );
  }

  Future<void> _submitRating() async {
    try {
      await _service.rateWorker(
        workerId: widget.workerId,
        raterId: widget.viewer.uid,
        stars: _myStars,
      );
      if (mounted) {
        setState(() => _alreadyRated = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('شكرًا لك، تم إرسال تقييمك ✅')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر إرسال التقييم، حاول مجددًا.')),
        );
      }
    }
  }

  Future<void> _openChat() async {
    final worker = await _service.getUser(widget.workerId);
    if (worker == null || !mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          myUser: widget.viewer,
          other: worker,
        ),
      ),
    );
  }
}
