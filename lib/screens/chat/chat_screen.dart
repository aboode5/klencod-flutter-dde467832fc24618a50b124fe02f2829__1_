import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../models/chat_models.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

/// شاشة محادثة فردية
class ChatScreen extends StatefulWidget {
  final AppUser myUser;
  final AppUser other;

  const ChatScreen({super.key, required this.myUser, required this.other});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final FirestoreService _service = FirestoreService();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;

  String get _chatId =>
      FirestoreService.chatIdFor(widget.myUser.uid, widget.other.uid);

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    _input.clear();

    try {
      await _service.sendMessage(
        myUid: widget.myUser.uid,
        myName: widget.myUser.name,
        myRole: widget.myUser.role,
        otherUid: widget.other.uid,
        otherName: widget.other.name,
        otherRole: widget.other.role,
        text: text,
      );
      // تمرير تلقائي لآخر رسالة
      if (_scroll.hasClients) {
        await Future.delayed(const Duration(milliseconds: 150));
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            UserAvatar(
              url: widget.other.avatarUrl,
              initials: widget.other.initials,
              radius: 17,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.other.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    widget.other.isWorker
                        ? (widget.other.profession ?? 'عامل')
                        : 'صاحب عمل',
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: _service.messagesStream(_chatId),
              builder: (context, snap) {
                if (!snap.hasData) return const LoadingView();
                final msgs = snap.data!;

                if (msgs.isEmpty) {
                  return const EmptyState(
                    icon: Icons.forum_outlined,
                    title: 'ابدأ المحادثة',
                    subtitle: 'أرسل أول رسالة وابدأ التفاهم.',
                  );
                }

                return ListView.builder(
                  controller: _scroll,
                  reverse: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: msgs.length,
                  itemBuilder: (context, i) {
                    // القائمة معكوسة: آخر رسالة أولًا
                    final msg = msgs[msgs.length - 1 - i];
                    final mine = msg.senderId == widget.myUser.uid;
                    return _bubble(msg, mine);
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'اكتب رسالتك…',
                        fillColor: Colors.white,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              const BorderSide(color: AppColors.divider),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: _sending
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.send_rounded,
                              color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(ChatMessage msg, bool mine) {
    return Align(
      alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(mine ? 4 : 16),
            bottomRight: Radius.circular(mine ? 16 : 4),
          ),
          border: mine ? null : Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              msg.text,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.5,
                color: mine ? Colors.white : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              timeAgo(msg.createdAt),
              style: TextStyle(
                fontSize: 10,
                color: mine ? Colors.white70 : AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
