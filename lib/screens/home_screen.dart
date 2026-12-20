import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../models/app_user.dart';
import '../screens/jobs/browse_jobs_screen.dart';
import '../screens/jobs/my_jobs_screen.dart';
import '../screens/workers/browse_workers_screen.dart';
import '../screens/applications/my_applications_screen.dart';
import '../screens/chat/chat_list_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../services/firestore_service.dart';

class HomeScreen extends StatelessWidget {
  final AppUser user;

  const HomeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    // نبثّ على ملف المستخدم حتى تنعكس التعديلات (اسم، صورة…) فورًا
    return StreamBuilder<AppUser?>(
      stream: FirestoreService().userStream(user.uid),
      builder: (context, snap) {
        final u = snap.data ?? user;
        return _HomeBody(user: u);
      },
    );
  }
}

class _HomeBody extends StatefulWidget {
  final AppUser user;
  const _HomeBody({required this.user});

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    final List<(IconData, String)> tabs;
    if (user.isWorker) {
      tabs = const [
        (Icons.work_rounded, 'الوظائف'),
        (Icons.description_outlined, 'طلباتي'),
        (Icons.chat_bubble_outline_rounded, 'المحادثات'),
        (Icons.person_outline_rounded, 'حسابي'),
      ];
    } else {
      tabs = const [
        (Icons.people_alt_rounded, 'العمال'),
        (Icons.work_rounded, 'وظائفي'),
        (Icons.chat_bubble_outline_rounded, 'المحادثات'),
        (Icons.person_outline_rounded, 'حسابي'),
      ];
    }

    final screens = <Widget>[
      user.isWorker
          ? BrowseJobsScreen(user: user)
          : BrowseWorkersScreen(user: user),
      user.isWorker
          ? MyApplicationsScreen(user: user)
          : MyJobsScreen(user: user),
      ChatListScreen(user: user),
      ProfileScreen(user: user),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          height: 68,
          backgroundColor: Colors.white,
          indicatorColor: AppColors.primaryLight,
          labelTextStyle: WidgetStatePropertyAll(
            TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _indexColor(_index, tabs.indexOf(tabs[_index])),
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            for (var i = 0; i < tabs.length; i++)
              NavigationDestination(
                icon: Icon(tabs[i].$1),
                selectedIcon: Icon(tabs[i].$1, color: AppColors.primary),
                label: tabs[i].$2,
              ),
          ],
        ),
      ),
    );
  }

  Color _indexColor(int current, int i) =>
      current == i ? AppColors.primary : AppColors.textGrey;
}
