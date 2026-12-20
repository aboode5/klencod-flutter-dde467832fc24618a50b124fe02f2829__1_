import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/app_user.dart';
import '../../models/chat_models.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';
import 'chat_screen.dart';

/// قائمة المحادثات
class ChatListScreen extends StatelessWidget {
  final AppUser user;

  const ChatListScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('المحادثات'),
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<List<Chat>>(
        stream: service.chatsStream(user.uid),
        builder: (context, snap) {
          if (snap.hasError) {
            return const ErrorView(message: 'حدث خطأ أثناء تحميل المحادثات.');
          }
          if (!snap.hasData) return const LoadingView();

          final chats = snap.data!;
          if (chats.isEmpty) {
            return EmptyState(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'لا توجد محادثات بعد',
              subtitle: user.isWorker
                  ? 'عند تقديمك على وظيفة واتفاقك مع صاحب العمل ستظهر محادثاتك هنا.'
                  : 'راسل أي عامل من صفحته الشخصية لبدء محادثة.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 4, bottom: 16),
            itemCount: chats.length,
            itemBuilder: (context, i) {
              final chat = chats[i];
              final otherUid = chat.participants
                  .firstWhere((p) => p != user.uid, orElse: () => user.uid);
              final otherName = chat.otherName(user.uid);
              final mine = chat.lastSenderId == user.uid;

              return ListTile(
                leading: UserAvatar(
                  initials: otherName.isNotEmpty ? otherName[0] : '؟',
                  radius: 24,
                ),
                title: Text(
                  otherName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    mine ? 'أنت: ${chat.lastMessage}' : chat.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textGrey),
                  ),
                ),
                trailing: Text(
                  timeAgo(chat.lastMessageAt),
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textGrey),
                ),
                onTap: () async {
                  final other = await service.getUser(otherUid);
                  if (other == null || !context.mounted) return;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(myUser: user, other: other),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
