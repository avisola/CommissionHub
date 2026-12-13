import 'package:material_ui/material_ui.dart';

import '../services/app_data_service.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/photo_placeholder.dart';
import 'browse/browse_screen.dart';
import 'calendar/calendar_screen.dart';
import 'messages/messages_screen.dart';
import 'profile/profile_view_screen.dart';

class MainScreen extends StatefulWidget {
  final AppDataService dataService;

  const MainScreen({super.key, required this.dataService});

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
          CalendarScreen(dataService: widget.dataService),
          MessagesScreen(dataService: widget.dataService),
          ProfileViewScreen(dataService: widget.dataService),
        ];
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 1120) {
              return _buildDesktopLayout(context, screens, isTalent);
            }
            return Scaffold(
              body: IndexedStack(index: _currentIndex, children: screens),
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
                      isTalent
                          ? Icons.storefront_outlined
                          : Icons.people_outline,
                      isTalent ? Icons.storefront : Icons.people,
                    ),
                    _buildNavItem(
                      1,
                      'Calendar',
                      Icons.calendar_month_outlined,
                      Icons.calendar_month,
                    ),
                    _buildNavItem(
                      2,
                      'Messages',
                      Icons.chat_bubble_outline,
                      Icons.chat_bubble,
                    ),
                    _buildProfileNavItem(3, 'Profile'),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDesktopLayout(
    BuildContext context,
    List<Widget> screens,
    bool isTalent,
  ) {
    final user = widget.dataService.currentUser;
    final screenTitles = [
      isTalent ? 'Campus marketplace' : 'Find campus talent',
      'Calendar & deadlines',
      'Project messages',
      'Your profile',
    ];

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      drawer: AppDrawer(dataService: widget.dataService),
      body: SafeArea(
        child: Column(
          children: [
            _buildMarketplaceHeader(),
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 220,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        right: BorderSide(color: AppTheme.borderSubtle),
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 16, 24),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppTheme.primaryBlue,
                                        Color(0xFF9B5CF6),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: const Icon(
                                    Icons.hub_outlined,
                                    color: Colors.white,
                                    size: 23,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Text(
                                    'CommissionHub',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                      color: AppTheme.textDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _buildDesktopNavItem(
                            0,
                            'Marketplace',
                            Icons.storefront_outlined,
                            selected: isTalent,
                            onTap: () {
                              widget.dataService.setRole(UserRole.talent);
                              setState(() => _currentIndex = 0);
                            },
                          ),
                          _buildDesktopNavItem(
                            0,
                            'My Commissions',
                            Icons.work_history_outlined,
                            selected: !isTalent,
                            onTap: () {
                              widget.dataService.setRole(UserRole.client);
                              setState(() => _currentIndex = 0);
                            },
                          ),
                          _buildDesktopNavItem(
                            1,
                            'Calendar',
                            Icons.calendar_month_outlined,
                          ),
                          _buildDesktopNavItem(
                            2,
                            'Messages',
                            Icons.chat_bubble_outline,
                            badge: widget.dataService.conversations.length,
                          ),
                          _buildDesktopNavItem(
                            3,
                            'Profile & Portfolio',
                            Icons.person_outline,
                          ),
                          const Spacer(),
                          Container(
                            margin: const EdgeInsets.all(14),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppTheme.blueLight,
                              borderRadius: BorderRadius.circular(17),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  color: AppTheme.primaryBlue,
                                  size: 21,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Campus-first, student-powered.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Connect, commission, create.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          height: 72,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            border: Border(
                              bottom: BorderSide(color: AppTheme.borderSubtle),
                            ),
                          ),
                          child: Row(
                            children: [
                              Builder(
                                builder: (context) => IconButton(
                                  tooltip: 'Open campus menu',
                                  onPressed: () =>
                                      Scaffold.of(context).openDrawer(),
                                  icon: const Icon(Icons.menu_rounded),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    screenTitles[_currentIndex],
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.textDark,
                                    ),
                                  ),
                                  const Text(
                                    'Connect. Commission. Create.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textMedium,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              _buildRoleSwitch(isTalent),
                              const SizedBox(width: 14),
                              IconButton(
                                tooltip: 'Messages',
                                onPressed: () =>
                                    setState(() => _currentIndex = 2),
                                icon: const Icon(
                                  Icons.chat_bubble_outline,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              const SizedBox(width: 8),
                              PhotoPlaceholder.avatar(
                                radius: 19,
                                imageUrl: user.avatarUrl,
                                icon: Icons.person_outline,
                              ),
                              const SizedBox(width: 10),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 150,
                                ),
                                child: Text(
                                  user.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Sign out',
                                onPressed: () => widget.dataService.signOut(),
                                icon: const Icon(Icons.logout, size: 19),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: IndexedStack(
                            index: _currentIndex,
                            children: screens,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarketplaceHeader() {
    return Container(
      height: 82,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFFCFF), Color(0xFFF0EAFE)],
        ),
        border: Border(bottom: BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryBlue, Color(0xFF9B5CF6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(Icons.hub_rounded, color: Colors.white, size: 29),
          ),
          const SizedBox(width: 13),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                  ),
                  children: [
                    TextSpan(
                      text: 'Commission',
                      style: TextStyle(color: AppTheme.textDark),
                    ),
                    TextSpan(
                      text: 'Hub',
                      style: TextStyle(color: AppTheme.primaryBlue),
                    ),
                  ],
                ),
              ),
              const Text(
                'The Campus Commission Marketplace',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.textMedium,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(width: 18),
          Container(width: 1, height: 34, color: AppTheme.blueBorder),
          const SizedBox(width: 16),
          const Text(
            'Connect. Commission. Create.',
            style: TextStyle(
              color: AppTheme.primaryBlue,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          _trustPill(
            Icons.school_outlined,
            'Campus verified',
            onTap: () => _showTrustDetails(
              'Campus verified',
              'Campus verification status is shown on member profiles and marketplace listings.',
            ),
          ),
          const SizedBox(width: 8),
          _trustPill(
            Icons.shield_outlined,
            'Secure escrow',
            onTap: () => _showTrustDetails(
              'Secure escrow',
              'Escrow values in this build are demo data. The app does not process or hold real payments.',
            ),
          ),
          const SizedBox(width: 8),
          _trustPill(
            Icons.swap_horiz_rounded,
            'Talent + Client',
            onTap: () {
              widget.dataService.toggleRole();
              final mode = widget.dataService.currentRole == UserRole.talent
                  ? 'Talent'
                  : 'Client';
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Switched to $mode mode.')),
              );
            },
          ),
          const SizedBox(width: 8),
          _trustPill(
            Icons.star_outline_rounded,
            'Ratings & reviews',
            onTap: () => _showTrustDetails(
              'Ratings & reviews',
              'After a commission is completed, its participants can leave a review. Ratings and review counts appear on member profiles.',
            ),
          ),
        ],
      ),
    );
  }

  void _showTrustDetails(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _trustPill(
    IconData icon,
    String label, {
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: label == 'Talent + Client' ? 'Switch mode' : 'Learn more',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppTheme.blueBorder.withValues(alpha: 0.8),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: AppTheme.primaryBlue),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: const TextStyle(
                    color: AppTheme.textDark,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleSwitch(bool isTalent) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF2EEFF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _roleButton(UserRole.talent, 'Talent', isTalent),
          _roleButton(UserRole.client, 'Client', !isTalent),
        ],
      ),
    );
  }

  Widget _roleButton(UserRole role, String label, bool selected) {
    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: () => widget.dataService.setRole(role),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppTheme.textMedium,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopNavItem(
    int index,
    String label,
    IconData icon, {
    int badge = 0,
    bool? selected,
    VoidCallback? onTap,
  }) {
    final isSelected = selected ?? _currentIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: isSelected ? AppTheme.blueLight : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap ?? () => setState(() => _currentIndex = index),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: isSelected
                      ? AppTheme.primaryBlue
                      : AppTheme.textMedium,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected
                          ? AppTheme.primaryBlue
                          : AppTheme.textDark,
                      fontSize: 12.5,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                ),
                if (badge > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$badge',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    String label,
    IconData icon,
    IconData activeIcon,
  ) {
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
              imageUrl: widget.dataService.currentUser.avatarUrl,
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
