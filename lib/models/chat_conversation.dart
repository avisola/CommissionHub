import 'dart:typed_data';

class ChatMessage {
  final String id;
  final String text;
  final bool isMe;
  final String timestamp;
  final bool isEscrowAction;
  final String? escrowActionDetails;
  final String? attachmentPath;
  final String? attachmentName;
  final String? attachmentContentType;
  final int? attachmentSize;
  final Uint8List? attachmentBytes;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.timestamp,
    this.isEscrowAction = false,
    this.escrowActionDetails,
    this.attachmentPath,
    this.attachmentName,
    this.attachmentContentType,
    this.attachmentSize,
    this.attachmentBytes,
  });
}

class ChatConversation {
  final String id;
  final String? otherUserId;
  final String otherUserName;
  final String otherUserAvatar;
  final bool isVerified;
  final String otherUserRole;
  final String lastMessage;
  final String lastMessageTime;
  final bool isYourMove;
  final bool isMatchStory;
  final String? activeJobTitle;
  final double? escrowAmount;
  final String? escrowStatus; // "Escrow Funded ($350)", "Milestone In Review", "Payment Released"
  final List<ChatMessage> messages;

  ChatConversation({
    required this.id,
    this.otherUserId,
    required this.otherUserName,
    required this.otherUserAvatar,
    required this.isVerified,
    required this.otherUserRole,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.isYourMove,
    this.isMatchStory = false,
    this.activeJobTitle,
    this.escrowAmount,
    this.escrowStatus,
    required this.messages,
  });

  ChatConversation copyWith({
    String? id,
    String? otherUserId,
    String? otherUserName,
    String? otherUserAvatar,
    bool? isVerified,
    String? otherUserRole,
    String? lastMessage,
    String? lastMessageTime,
    bool? isYourMove,
    bool? isMatchStory,
    String? activeJobTitle,
    double? escrowAmount,
    String? escrowStatus,
    List<ChatMessage>? messages,
  }) {
    return ChatConversation(
      id: id ?? this.id,
      otherUserId: otherUserId ?? this.otherUserId,
      otherUserName: otherUserName ?? this.otherUserName,
      otherUserAvatar: otherUserAvatar ?? this.otherUserAvatar,
      isVerified: isVerified ?? this.isVerified,
      otherUserRole: otherUserRole ?? this.otherUserRole,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      isYourMove: isYourMove ?? this.isYourMove,
      isMatchStory: isMatchStory ?? this.isMatchStory,
      activeJobTitle: activeJobTitle ?? this.activeJobTitle,
      escrowAmount: escrowAmount ?? this.escrowAmount,
      escrowStatus: escrowStatus ?? this.escrowStatus,
      messages: messages ?? this.messages,
    );
  }
}
