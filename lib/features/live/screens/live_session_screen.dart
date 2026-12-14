import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/app_notifier.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../auth/services/auth_service.dart';
import '../../courses/widgets/course_video_player.dart';

class LiveChatMessage {
  final String id;
  final String sender;
  final String message;
  final String time;
  final bool isInstructor;
  final bool isCurrentUser;
  final Color avatarColor;

  const LiveChatMessage({
    required this.id,
    required this.sender,
    required this.message,
    required this.time,
    this.isInstructor = false,
    this.isCurrentUser = false,
    this.avatarColor = AppColors.primary,
  });
}

class LiveQuestion {
  final String id;
  final String sender;
  final String question;
  int upvotes;
  bool isUpvoted;

  LiveQuestion({
    required this.id,
    required this.sender,
    required this.question,
    required this.upvotes,
    this.isUpvoted = false,
  });
}

class FloatingReaction {
  final Key key;
  final String emoji;
  final double startX;

  FloatingReaction({
    required this.key,
    required this.emoji,
    required this.startX,
  });
}

class LiveSessionScreen extends StatefulWidget {
  final String? title;
  final String? instructorName;

  const LiveSessionScreen({
    super.key,
    this.title,
    this.instructorName,
  });

  @override
  State<LiveSessionScreen> createState() => _LiveSessionScreenState();
}

class _LiveSessionScreenState extends State<LiveSessionScreen>
    with TickerProviderStateMixin {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  final Random _random = Random();

  bool _isFollowing = false;
  bool _handRaised = false;
  final int _viewerCount = 1420;
  int _activeTab = 0; // 0 = Chat, 1 = Q&A

  RealtimeChannel? _liveChannel;
  final List<FloatingReaction> _reactions = [];

  final List<LiveChatMessage> _messages = [
    const LiveChatMessage(
      id: 'm1',
      sender: 'م. أحمد علي',
      message: 'أهلاً بكم جميعاً في الورشة المباشرة! اكتبوا أسئلتكم واستفساراتكم وسأجيب عليها تباعاً.',
      time: '18:00',
      isInstructor: true,
      avatarColor: AppColors.primaryLight,
    ),
  ];

  final List<LiveQuestion> _questions = [
    LiveQuestion(
      id: 'q1',
      sender: 'محمود سامي',
      question: 'كيف يمكن تحسين أداء الرسوم المتحركة في القوائم الطويلة في Flutter؟',
      upvotes: 24,
    ),
    LiveQuestion(
      id: 'q2',
      sender: 'ريم إبراهيم',
      question: 'ما هو الفرق العملي بين Provider و Bloc في المشاريع الكبيرة؟',
      upvotes: 19,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _setupRealtimeChat();
  }

  void _setupRealtimeChat() {
    try {
      final client = Supabase.instance.client;
      _liveChannel = client.channel('live_session_room')
        ..onBroadcast(
          event: 'chat_msg',
          callback: (payload) {
            if (!mounted) return;
            final sender = payload['sender']?.toString() ?? 'مستخدم';
            final text = payload['message']?.toString() ?? '';
            final time = payload['time']?.toString() ?? '';
            final isInstructor = payload['is_instructor'] == true;

            if (text.isNotEmpty) {
              setState(() {
                _messages.add(
                  LiveChatMessage(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    sender: sender,
                    message: text,
                    time: time,
                    isInstructor: isInstructor,
                    avatarColor: Colors.primaries[sender.hashCode.abs() % Colors.primaries.length],
                  ),
                );
              });
              _scrollToBottom();
            }
          },
        )
        ..subscribe();
    } catch (e) {
      debugPrint('Realtime channel error: $e');
    }
  }

  @override
  void dispose() {
    _liveChannel?.unsubscribe();
    _chatController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;

    final now = DateTime.now();
    final timeStr = '${now.hour}:${now.minute.toString().padLeft(2, '0')}';
    final user = AuthService.currentUser;
    final userName = (user?.userMetadata?['full_name'] as String?)?.trim() ?? 'أنت';

    final newMsg = LiveChatMessage(
      id: now.millisecondsSinceEpoch.toString(),
      sender: userName,
      message: text,
      time: timeStr,
      isCurrentUser: true,
      avatarColor: AppColors.primary,
    );

    setState(() {
      _messages.add(newMsg);
      _chatController.clear();
    });

    _scrollToBottom();

    // Broadcast in real-time via Supabase to other connected users
    try {
      _liveChannel?.sendBroadcastMessage(
        event: 'chat_msg',
        payload: {
          'sender': userName,
          'message': text,
          'time': timeStr,
          'is_instructor': false,
        },
      );
    } catch (_) {}
  }

  void _addReaction(String emoji) {
    final key = UniqueKey();
    final startX = _random.nextDouble() * 60 + 20;

    setState(() {
      _reactions.add(FloatingReaction(key: key, emoji: emoji, startX: startX));
    });

    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() {
          _reactions.removeWhere((r) => r.key == key);
        });
      }
    });
  }

  void _showAddQuestionDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: AppNotifier.instance.textDirection,
        child: AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'طرح سؤال للمحاضر',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: controller,
            maxLines: 3,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'اكتب سؤالك بوضوح ليجيب عليه المحاضر مباشرة...',
              hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              filled: true,
              fillColor: AppColors.surfaceSecondary,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                final qText = controller.text.trim();
                if (qText.isNotEmpty) {
                  setState(() {
                    _questions.insert(
                      0,
                      LiveQuestion(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        sender: 'أنت',
                        question: qText,
                        upvotes: 1,
                        isUpvoted: true,
                      ),
                    );
                    _activeTab = 1;
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم إرسال سؤالك للمحاضر بنجاح'),
                      backgroundColor: AppColors.primaryDark,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('إرسال السؤال'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessionTitle = widget.title ?? 'بناء واجهات تفاعلية متقدمة وحلول Realtime في Flutter';
    final instructor = widget.instructorName ?? 'م. أحمد علي';

    return Directionality(
      textDirection: AppNotifier.instance.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: Center(
              child: AnimatedTapIcon(
                icon: Icons.arrow_back_rounded,
                size: 18,
                useSurface: true,
                borderRadius: 14,
                tooltip: 'رجوع',
                onTap: () => Navigator.maybePop(context),
              ),
            ),
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pulsing Red Live Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.live.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.live, width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.live,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: AppColors.live, blurRadius: 6, spreadRadius: 1),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'مباشر',
                      style: TextStyle(
                        color: AppColors.live,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Viewers counter
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.visibility_rounded, color: Colors.white70, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '$_viewerCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          centerTitle: true,
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: IconButton(
                icon: const Icon(Icons.share_outlined, color: AppColors.textPrimary, size: 20),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم نسخ رابط البث المباشر للمشاركة'),
                      backgroundColor: AppColors.primaryDark,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            Column(
              children: [
                // Live Stream Video Player
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: CourseVideoPlayer(
                    videoUrl: 'https://vjs.zencdn.net/v/oceans.mp4',
                    title: sessionTitle,
                    isLive: true,
                    autoPlay: false,
                  ),
                ),

                // Instructor & Topic Info Bar
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 14, 8),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    borderRadius: 16,
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primaryLight.withValues(alpha: 0.3),
                          child: const Icon(Icons.person, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    instructor,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.verified, color: AppColors.primaryLight, size: 14),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                sessionTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _isFollowing = !_isFollowing;
                            });
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: _isFollowing
                                ? Colors.white10
                                : AppColors.primary.withValues(alpha: 0.25),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: _isFollowing ? AppColors.border : AppColors.primary,
                              ),
                            ),
                          ),
                          child: Text(
                            _isFollowing ? 'متابع' : 'متابعة',
                            style: TextStyle(
                              color: _isFollowing ? AppColors.textSecondary : AppColors.primaryLight,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Tabs: Live Chat vs Q&A
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      _buildTabItem(0, 'الدردشة المباشرة', Icons.chat_bubble_outline_rounded, _messages.length),
                      const SizedBox(width: 10),
                      _buildTabItem(1, 'الأسئلة والأجوبة', Icons.help_outline_rounded, _questions.length),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // Active Tab Content
                Expanded(
                  child: _activeTab == 0 ? _buildChatList() : _buildQuestionsList(),
                ),

                // Bottom Interactive Controls & Input
                _buildBottomInputBar(),
              ],
            ),

            // Floating Animated Reactions
            Positioned(
              right: 20,
              bottom: 80,
              child: IgnorePointer(
                child: SizedBox(
                  width: 90,
                  height: 320,
                  child: Stack(
                    children: _reactions.map((r) => _buildAnimatedReaction(r)).toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(int index, String title, IconData icon, int count) {
    final isActive = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary.withValues(alpha: 0.18) : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isActive ? AppColors.primaryLight : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : Colors.white12,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatList() {
    return ListView.builder(
      controller: _chatScrollController,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final msg = _messages[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: msg.avatarColor.withValues(alpha: 0.25),
                child: Text(
                  msg.sender.characters.first,
                  style: TextStyle(
                    color: msg.avatarColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: msg.isCurrentUser
                        ? AppColors.primary.withValues(alpha: 0.2)
                        : (msg.isInstructor
                            ? AppColors.primaryLight.withValues(alpha: 0.12)
                            : AppColors.surface),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: msg.isCurrentUser
                          ? AppColors.primary
                          : (msg.isInstructor ? AppColors.primaryLight : AppColors.border),
                      width: msg.isInstructor ? 1.2 : 0.8,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                msg.sender,
                                style: TextStyle(
                                  color: msg.isInstructor
                                      ? AppColors.primaryLight
                                      : (msg.isCurrentUser ? AppColors.primaryLight : AppColors.textPrimary),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (msg.isInstructor) ...[
                                const SizedBox(width: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight.withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'المحاضر',
                                    style: TextStyle(
                                      color: AppColors.primaryLight,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            msg.time,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        msg.message,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuestionsList() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'الأسئلة الأكثر تصويتاً تجاب أولاً',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              TextButton.icon(
                onPressed: _showAddQuestionDialog,
                icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                label: const Text('اسأل المحاضر'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryLight,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            itemCount: _questions.length,
            itemBuilder: (context, index) {
              final q = _questions[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassCard(
                  padding: const EdgeInsets.all(12),
                  borderRadius: 14,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Upvote button
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            q.isUpvoted = !q.isUpvoted;
                            q.upvotes += q.isUpvoted ? 1 : -1;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: q.isUpvoted
                                ? AppColors.primary.withValues(alpha: 0.3)
                                : Colors.white10,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: q.isUpvoted ? AppColors.primary : AppColors.border,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.thumb_up_rounded,
                                size: 16,
                                color: q.isUpvoted ? AppColors.primaryLight : AppColors.textSecondary,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${q.upvotes}',
                                style: TextStyle(
                                  color: q.isUpvoted ? AppColors.primaryLight : AppColors.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              q.sender,
                              style: const TextStyle(
                                color: AppColors.primaryLight,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              q.question,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBottomInputBar() {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Quick Reactions Row + Raise Hand Button
            Row(
              children: [
                // Raise hand button
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _handRaised = !_handRaised;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _handRaised
                              ? 'تم إرسال طلب التحدث للمحاضر ✋ (دورك #2)'
                              : 'تم خفض اليد',
                        ),
                        duration: const Duration(seconds: 2),
                        backgroundColor: AppColors.primaryDark,
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: _handRaised
                        ? AppColors.primary.withValues(alpha: 0.25)
                        : Colors.transparent,
                    side: BorderSide(
                      color: _handRaised ? AppColors.primary : AppColors.border,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: Icon(
                    Icons.pan_tool_rounded,
                    size: 16,
                    color: _handRaised ? const Color(0xFFFBBF24) : AppColors.textSecondary,
                  ),
                  label: Text(
                    _handRaised ? 'يدك مرفوعة' : 'رفع اليد',
                    style: TextStyle(
                      color: _handRaised ? Colors.white : AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),

                // Reaction emojis
                _buildReactionButton('❤️'),
                const SizedBox(width: 6),
                _buildReactionButton('👏'),
                const SizedBox(width: 6),
                _buildReactionButton('🔥'),
                const SizedBox(width: 6),
                _buildReactionButton('💡'),
              ],
            ),
            const SizedBox(height: 8),

            // Message text field
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: _chatController,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13.5),
                      onSubmitted: (_) => _sendMessage(),
                      decoration: const InputDecoration(
                        hintText: 'اكتب رسالة أو سؤال في البث المباشر...',
                        hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppGradients.button,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReactionButton(String emoji) {
    return GestureDetector(
      onTap: () => _addReaction(emoji),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white10,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white12),
        ),
        child: Center(
          child: Text(
            emoji,
            style: const TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedReaction(FloatingReaction reaction) {
    return TweenAnimationBuilder<double>(
      key: reaction.key,
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 2000),
      builder: (context, value, child) {
        final dy = (1.0 - value) * 260;
        final opacity = value < 0.2 ? value * 5 : (value > 0.8 ? (1.0 - value) * 5 : 1.0);
        final scale = 0.8 + (value * 0.4);

        return Positioned(
          right: reaction.startX,
          bottom: 280 - dy,
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: scale,
              child: Text(
                reaction.emoji,
                style: const TextStyle(fontSize: 28),
              ),
            ),
          ),
        );
      },
    );
  }
}
