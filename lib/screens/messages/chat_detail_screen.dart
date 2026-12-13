import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mime/mime.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/app_theme.dart';
import '../../models/chat_conversation.dart';
import '../../services/app_data_service.dart';
import '../../widgets/verified_badge.dart';
import '../../widgets/photo_placeholder.dart';
import '../profile/public_profile_screen.dart';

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
  final ScrollController _messagesScrollController = ScrollController();
  final Map<String, Future<String>> _attachmentUrlFutures = {};
  late final Stream<List<Map<String, dynamic>>> _messageStream;
  bool _isUploadingAttachment = false;
  String? _latestRenderedMessageId;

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
  Future<void> _pickAndSendAttachment() async {
    if (_isUploadingAttachment) return;
    setState(() => _isUploadingAttachment = true);
    try {
      final files = await FilePicker.pickFiles(type: FileType.any);
      if (files.isEmpty) return;
      final file = files.single;
      final bytes = await file.readAsBytes();
      final contentType =
          lookupMimeType(file.name, headerBytes: bytes) ??
          'application/octet-stream';
      await widget.dataService.sendMessageAttachment(
        conversationId: widget.conversation.id,
        bytes: bytes,
        fileName: file.name,
        contentType: contentType,
        caption: _messageController.text,
      );
      _messageController.clear();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Media could not be sent: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingAttachment = false);
    }
  }

  Future<void> _openAttachment(ChatMessage message) async {
    final path = message.attachmentPath;
    if (path == null) return;
    try {
      final url = await (_attachmentUrlFutures[path] ??=
          widget.dataService.createMessageAttachmentUrl(path));
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched) throw StateError('No app could open this attachment.');
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Attachment could not be opened: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  void _openOtherUserProfile() {
    final userId = widget.conversation.otherUserId;
    if (userId == null || userId.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PublicProfileScreen(
          userId: userId,
          dataService: widget.dataService,
        ),
      ),
    );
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
    _messagesScrollController.dispose();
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
                            child: InkWell(
                              onTap: _openOtherUserProfile,
                              child: Text(
                                widget.conversation.otherUserName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                  decoration: TextDecoration.underline,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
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
                      bottom: BorderSide(color: AppTheme.blueBorder.withValues(alpha: 0.5)),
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
                      final error = snapshot.error.toString();
                      final schemaMissing =
                          error.contains('public.messages') ||
                          error.contains('schema cache');
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                schemaMissing
                                    ? Icons.storage_rounded
                                    : Icons.cloud_off_rounded,
                                size: 42,
                                color: AppTheme.primaryBlue,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                schemaMissing
                                    ? 'Chat database setup is incomplete'
                                    : 'Could not load messages',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                schemaMissing
                                    ? 'Run supabase/schema.sql in the same project configured in lib/main.dart, then reopen this chat.'
                                    : error,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMedium,
                                  height: 1.4,
                                ),
                              ),
                              if (schemaMissing)
                                TextButton.icon(
                                  onPressed: widget.dataService.signOut,
                                  icon: const Icon(Icons.science_outlined),
                                  label: const Text('Return to sample accounts'),
                                ),
                            ],
                          ),
                        ),
                      );
                    }
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    final rows = [...snapshot.data!]
                      ..sort((first, second) {
                        final firstDate = DateTime.tryParse(
                          first['created_at']?.toString() ?? '',
                        );
                        final secondDate = DateTime.tryParse(
                          second['created_at']?.toString() ?? '',
                        );
                        if (firstDate == null || secondDate == null) {
                          return first['id'].toString().compareTo(
                            second['id'].toString(),
                          );
                        }
                        final chronologicalOrder = firstDate.compareTo(
                          secondDate,
                        );
                        return chronologicalOrder != 0
                            ? chronologicalOrder
                            : first['id'].toString().compareTo(
                                second['id'].toString(),
                              );
                      });
                    if (rows.isEmpty) {
                      return const Center(child: Text('Say hello and start the project conversation.'));
                    }
                    final latestId = rows.last['id'].toString();
                    if (_latestRenderedMessageId != latestId) {
                      _latestRenderedMessageId = latestId;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (_messagesScrollController.hasClients) {
                          _messagesScrollController.animateTo(
                            _messagesScrollController.position.maxScrollExtent,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                          );
                        }
                      });
                    }
                    return ListView.builder(
                      controller: _messagesScrollController,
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
                            attachmentPath:
                                row['attachment_path']?.toString(),
                            attachmentName:
                                row['attachment_name']?.toString(),
                            attachmentContentType:
                                row['attachment_content_type']?.toString(),
                            attachmentSize: row['attachment_size'] is int
                                ? row['attachment_size'] as int
                                : int.tryParse(
                                    row['attachment_size']?.toString() ?? '',
                                  ),
                            attachmentBytes: row['attachment_bytes'] is Uint8List
                                ? row['attachment_bytes'] as Uint8List
                                : null,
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
                        icon: _isUploadingAttachment
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(
                                Icons.attach_file,
                                color: AppTheme.textMedium,
                              ),
                        tooltip: 'Attach a file or media',
                        onPressed: _isUploadingAttachment
                            ? null
                            : _pickAndSendAttachment,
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
            if (msg.attachmentName != null) _buildAttachmentBubble(msg),
            if (msg.text.isNotEmpty && msg.text != msg.attachmentName)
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

  Widget _buildAttachmentBubble(ChatMessage message) {
    final contentType = message.attachmentContentType ?? '';
    final isImage = contentType.startsWith('image/');
    final bytes = message.attachmentBytes;
    if (bytes != null && isImage) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.memory(
            bytes,
            width: 220,
            height: 180,
            fit: BoxFit.cover,
          ),
        ),
      );
    }
    final path = message.attachmentPath;
    if (path != null && isImage) {
      final urlFuture = _attachmentUrlFutures.putIfAbsent(
        path,
        () => widget.dataService.createMessageAttachmentUrl(path),
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: FutureBuilder<String>(
          future: urlFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              if (snapshot.hasError) {
                _attachmentUrlFutures.remove(path);
                return _attachmentTile(message);
              }
              return const SizedBox(
                width: 200,
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return GestureDetector(
              onTap: () => _openAttachment(message),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  snapshot.data!,
                  width: 220,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _attachmentTile(message),
                ),
              ),
            );
          },
        ),
      );
    }
    return _attachmentTile(message);
  }

  Widget _attachmentTile(ChatMessage message) {
    final name = message.attachmentName ?? 'Attachment';
    final contentType = message.attachmentContentType ?? '';
    final icon = contentType.startsWith('video/')
        ? Icons.video_file_outlined
        : contentType.startsWith('audio/')
        ? Icons.audio_file_outlined
        : contentType.startsWith('image/')
        ? Icons.image_outlined
        : Icons.insert_drive_file_outlined;
    return InkWell(
      onTap: () {
        if (message.attachmentPath == null &&
            message.attachmentBytes != null &&
            mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Sample attachments are only kept in this demo session.'),
            ),
          );
          return;
        }
        _openAttachment(message);
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: message.isMe ? Colors.white : AppTheme.textDark,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: message.isMe ? Colors.white : AppTheme.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
