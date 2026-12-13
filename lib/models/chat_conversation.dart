class ChatMessage {
  final String id;
  final String text;
  final bool isMe;
  final String timestamp;
  final bool isEscrowAction;
  final String? escrowActionDetails;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.timestamp,
    this.isEscrowAction = false,
    this.escrowActionDetails,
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
}
