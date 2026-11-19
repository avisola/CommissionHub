import 'package:flutter/material.dart';
import '../services/app_data_service.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import '../widgets/photo_placeholder.dart';
import 'browse/browse_screen.dart';
import 'escrow/escrow_dashboard_screen.dart';
import 'calendar/calendar_screen.dart';
import 'messages/messages_screen.dart';
import 'profile/profile_view_screen.dart';

class MainScreen extends StatefulWidget {
  final AppDataService dataService;

  const MainScreen({
    super.key,
    required this.dataService,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.dataService,
      builder: (context, _) {
        final isTalent = widget.dataService.currentRole == UserRole.talent;

        final screens = [
          BrowseScreen(dataService: widget.dataService),
          EscrowDashboardScreen(dataService: widget.dataService),
          CalendarScreen(dataService: widget.dataService),
          MessagesScreen(dataService: widget.dataService),
          ProfileViewScreen(dataService: widget.dataService),
        ];

        return Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: screens,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey.shade200, width: 1),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  0,
                  isTalent ? 'Gigs / Tasks' : 'Find Talent',
                  isTalent ? Icons.storefront_outlined : Icons.people_outline,
                  isTalent ? Icons.storefront : Icons.people,
                ),
                _buildNavItem(1, 'Escrow', Icons.account_balance_wallet_outlined, Icons.account_balance_wallet),
                _buildNavItem(2, 'Calendar', Icons.calendar_month_outlined, Icons.calendar_month),
                _buildNavItem(3, 'Messages', Icons.chat_bubble_outline, Icons.chat_bubble),
                _buildProfileNavItem(4, 'Profile'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(int index, String label, IconData icon, IconData activeIcon) {
    final isSelected = _currentIndex == index;
    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSelected ? activeIcon : icon,
            size: 24,
            color: isSelected ? AppTheme.primaryBlue : Colors.grey.shade600,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? AppTheme.primaryBlue : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileNavItem(int index, String label) {
    final isSelected = _currentIndex == index;
    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
                width: 2,
              ),
            ),
            child: PhotoPlaceholder.avatar(
              radius: 11,
              icon: Icons.person_outline,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? AppTheme.primaryBlue : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
