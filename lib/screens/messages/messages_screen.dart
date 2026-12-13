import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../services/app_data_service.dart';
import '../../widgets/photo_placeholder.dart';
import 'chat_detail_screen.dart';

class MessagesScreen extends StatelessWidget {
  final AppDataService dataService;

  const MessagesScreen({super.key, required this.dataService});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: dataService,
      builder: (context, _) {
        final conversations = dataService.conversations;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              'Project conversations',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search, color: AppTheme.textDark),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: conversations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 54,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No messages yet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Messages related to commission tasks will appear here.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textMedium,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: conversations.length,
                  separatorBuilder: (_, __) => const Divider(
                    indent: 76,
                    height: 1,
                    color: Color(0xFFF0F2F5),
                  ),
                  itemBuilder: (context, index) {
                    final conv = conversations[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatDetailScreen(
                              conversation: conv,
                              dataService: dataService,
                            ),
                          ),
                        );
                      },
                      leading: PhotoPlaceholder.avatar(
                        radius: 26,
                        icon: Icons.person,
                      ),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              conv.otherUserName,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified,
                            color: AppTheme.primaryBlue,
                            size: 14,
                          ),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          conv.lastMessage,
                          style: TextStyle(
                            fontSize: 13,
                            color: conv.isYourMove
                                ? AppTheme.textDark
                                : AppTheme.textMedium,
                            fontWeight: conv.isYourMove
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            conv.lastMessageTime,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade400,
                            ),
                          ),
                          if (conv.escrowAmount != null) ...[
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.escrowVaultBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '\$${conv.escrowAmount!.toStringAsFixed(0)} Escrow',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF92400E),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
