import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/chat_conversation.dart';
import '../../services/app_data_service.dart';
import '../../widgets/verified_badge.dart';
import '../../widgets/photo_placeholder.dart';

class ChatDetailScreen extends StatefulWidget {
  final ChatConversation conversation;
  final AppDataService dataService;

  const ChatDetailScreen({
    super.key,
    required this.conversation,
    required this.dataService,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  late final Stream<List<Map<String, dynamic>>> _messageStream;

  @override
  void initState() {
    super.initState();
    _messageStream = widget.dataService.watchMessages(widget.conversation.id);
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    try {
      await widget.dataService.sendMessage(widget.conversation.id, text);
      _messageController.clear();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Message could not be sent: $error'), backgroundColor: Colors.red.shade700),
        );
      }
    }
  }

  void _releaseEscrow() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Release Escrow Funds?'),
        content: Text(
          'Are you sure you want to release \$${widget.conversation.escrowAmount?.toStringAsFixed(2)} to ${widget.conversation.otherUserName}? This action is final.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.escrowGreen),
            onPressed: () {
              Navigator.pop(context);
              widget.dataService.releaseEscrowPayment(widget.conversation.id);
            },
            child: const Text('Release Payment', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.dataService,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              children: [
                PhotoPlaceholder.avatar(
                  radius: 18,
                  icon: Icons.person,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              widget.conversation.otherUserName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          if (widget.conversation.isVerified)
                            const VerifiedBadge(size: 14),
                        ],
                      ),
                      Text(
                        widget.conversation.otherUserRole,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textMedium,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.shield_outlined, color: AppTheme.primaryBlue),
                tooltip: 'Escrow Security Details',
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.more_vert, color: AppTheme.textDark),
                onPressed: () {},
              ),
            ],
          ),
          body: Column(
            children: [
              // Pinned Escrow Status Header Card
              if (widget.conversation.escrowAmount != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.blueSurface,
                    border: Border(
                      bottom: BorderSide(color: AppTheme.blueBorder.withOpacity(0.5)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppTheme.escrowGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.lock, color: Colors.white, size: 16),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Active Job: ${widget.conversation.activeJobTitle ?? "Commission"}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                            ),
                            Text(
                              widget.conversation.escrowStatus ?? 'Funds in Escrow',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.escrowGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.escrowGreen,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: _releaseEscrow,
                        child: const Text(
                          'Release',
                          style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),

              // Chat Messages List
              Expanded(
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _messageStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text('Could not load messages: ${snapshot.error}'));
                    }
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    final rows = snapshot.data!;
                    if (rows.isEmpty) {
                      return const Center(child: Text('Say hello and start the project conversation.'));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: rows.length,
                      itemBuilder: (context, index) {
                        final row = rows[index];
                        final createdAt = DateTime.tryParse(row['created_at']?.toString() ?? '');
                        final timestamp = createdAt == null
                            ? ''
                            : TimeOfDay.fromDateTime(createdAt.toLocal()).format(context);
                        return _buildMessageBubble(
                          ChatMessage(
                            id: row['id'].toString(),
                            text: row['body']?.toString() ?? '',
                            isMe: row['sender_id'] == widget.dataService.currentUser.id,
                            timestamp: timestamp,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // Bottom Input Box
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.attach_file, color: AppTheme.textMedium),
                        onPressed: () {},
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F2F5),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: TextField(
                            controller: _messageController,
                            decoration: const InputDecoration(
                              hintText: 'Type milestone update or message...',
                              hintStyle: TextStyle(fontSize: 14, color: AppTheme.textLight),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (_) => _sendMessage(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.send, color: AppTheme.primaryBlue),
                        onPressed: _sendMessage,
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

  Widget _buildMessageBubble(ChatMessage msg) {
    if (msg.isEscrowAction) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.verified_user, color: AppTheme.primaryBlue, size: 16),
                const SizedBox(width: 6),
                Text(
                  msg.escrowActionDetails ?? 'Escrow Action',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              msg.text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, color: AppTheme.textDark),
            ),
            const SizedBox(height: 4),
            Text(
              msg.timestamp,
              style: const TextStyle(fontSize: 10, color: AppTheme.textLight),
            ),
          ],
        ),
      );
    }

    return Align(
      alignment: msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: msg.isMe ? AppTheme.primaryBlue : const Color(0xFFF0F2F5),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(msg.isMe ? 16 : 4),
            bottomRight: Radius.circular(msg.isMe ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              msg.text,
              style: TextStyle(
                fontSize: 14,
                color: msg.isMe ? Colors.white : AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              msg.timestamp,
              style: TextStyle(
                fontSize: 10,
                color: msg.isMe ? Colors.white70 : AppTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
