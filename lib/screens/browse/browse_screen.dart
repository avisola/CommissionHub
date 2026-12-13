import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../models/commission_item.dart';
import '../../services/app_data_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/photo_placeholder.dart';
import '../../widgets/verified_badge.dart';
import '../../widgets/image_viewer_dialog.dart';
import '../../widgets/marketplace_search_field.dart';
import '../messages/chat_detail_screen.dart';
import '../post/post_commission_modal.dart';
import 'task_bids_screen.dart';

class BrowseScreen extends StatelessWidget {
  final AppDataService dataService;

  const BrowseScreen({super.key, required this.dataService});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: dataService,
      builder: (context, _) {
        final isClient = dataService.currentRole == UserRole.client;
        final commissions = dataService.commissions;
        final talents = dataService.talents;
        final isDesktop = MediaQuery.sizeOf(context).width >= 1120;

        return Scaffold(
          backgroundColor: AppTheme.backgroundLight,
          drawer: isDesktop ? null : AppDrawer(dataService: dataService),
          appBar: isDesktop ? null : AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(
                  Icons.menu,
                  color: AppTheme.textDark,
                  size: 28,
                ),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            title: const Text(
              'CommissionHub',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.search,
                  color: AppTheme.textDark,
                  size: 24,
                ),
                tooltip: 'Search',
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final showDashboardRail = constraints.maxWidth >= 980;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // DISTINCT MODE BANNER & SWITCHER
                // Ensures talent and client are separate and clear so user is not confused
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  if (isClient)
                                    dataService.setRole(UserRole.talent);
                                },
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: !isClient
                                        ? AppTheme.primaryBlue
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.work_outline,
                                        size: 16,
                                        color: !isClient
                                            ? Colors.white
                                            : AppTheme.textMedium,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Talent Mode',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: !isClient
                                              ? Colors.white
                                              : AppTheme.textMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  if (!isClient)
                                    dataService.setRole(UserRole.client);
                                },
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isClient
                                        ? AppTheme.primaryBlue
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.business_center_outlined,
                                        size: 16,
                                        color: isClient
                                            ? Colors.white
                                            : AppTheme.textMedium,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Client Mode',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: isClient
                                              ? Colors.white
                                              : AppTheme.textMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            !isClient ? Icons.school : Icons.storefront,
                            size: 16,
                            color: !isClient
                                ? AppTheme.primaryBlue
                                : const Color(0xFF7C3AED),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              !isClient
                                  ? 'Talent View: Browse open client commissions to apply & earn.'
                                  : 'Client View: Hire verified student talents or post tasks.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textMedium,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (isClient)
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                              icon: const Icon(
                                Icons.add,
                                size: 16,
                                color: AppTheme.primaryBlue,
                              ),
                              label: const Text(
                                'Post Task',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => PostCommissionModal(
                                    dataService: dataService,
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (dataService.dataError != null)
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEEEE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            dataService.dataError!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            try {
                              await dataService.refreshCommissions();
                              await dataService.refreshTalents();
                            } catch (error) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Refresh failed: $error'),
                                  ),
                                );
                              }
                            }
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryBlue, Color(0xFF8A65F5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -12,
                        top: -20,
                        child: Icon(
                          Icons.auto_awesome,
                          size: 96,
                          color: Colors.white.withOpacity(0.13),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isClient
                                ? 'MAKE YOUR NEXT MOVE'
                                : 'YOUR CAMPUS, YOUR MARKETPLACE',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              letterSpacing: 1.4,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isClient
                                ? 'Meet your next\ncreative partner.'
                                : 'Good work starts\nright here.',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            isClient
                                ? 'Discover student talent. Build something brilliant.'
                                : 'Find real student gigs and get paid for your skills.',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                color: Color(0xFFFFC857),
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isClient
                                    ? '${talents.length} campus creatives to explore'
                                    : '${commissions.length} gigs ready to explore',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isDesktop)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: _dashboardMetric(
                            'Live commissions',
                            '${commissions.length}',
                            Icons.work_outline_rounded,
                            const Color(0xFFEDE8FF),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _dashboardMetric(
                            'Incoming bids',
                            '${dataService.myCommissions.fold<int>(0, (total, task) => total + task.currentBids)}',
                            Icons.layers_outlined,
                            const Color(0xFFFFF1D9),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _dashboardMetric(
                            'Campus talent',
                            '${talents.length}',
                            Icons.people_alt_outlined,
                            const Color(0xFFE5F5EF),
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: MarketplaceSearchField(
                    query: dataService.searchQuery,
                    onChanged: dataService.setSearchQuery,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppTheme.primaryBlue,
                      ),
                      const SizedBox(width: 7),
                      const Text(
                        'Campus',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value:
                              dataService.campuses.contains(
                                dataService.selectedCampus,
                              )
                              ? dataService.selectedCampus
                              : 'All campuses',
                          isExpanded: true,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: dataService.campuses
                              .map(
                                (campus) => DropdownMenuItem(
                                  value: campus,
                                  child: Text(
                                    campus,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (campus) {
                            if (campus != null) dataService.setCampus(campus);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Skill Category Filter Pills (includes default + any custom categories)
                Builder(
                  builder: (context) {
                    final defaultCategories = [
                      'Coding',
                      'Design',
                      'Tutoring',
                      'Writing',
                      'Translation',
                      'Tech Help',
                    ];
                    final dynamicCategories = commissions
                        .map((c) => c.category.trim())
                        .where(
                          (cat) =>
                              cat.isNotEmpty &&
                              !defaultCategories.contains(cat) &&
                              cat != 'All Skills',
                        )
                        .toSet()
                        .toList();

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          _buildSkillPill(context, 'All Skills', isIcon: false),
                          _buildSkillPill(context, 'Coding', icon: '💻'),
                          _buildSkillPill(context, 'Design', icon: '🎨'),
                          _buildSkillPill(context, 'Tutoring', icon: '📚'),
                          _buildSkillPill(context, 'Writing', icon: '✍️'),
                          _buildSkillPill(context, 'Translation', icon: '🌐'),
                          _buildSkillPill(context, 'Tech Help', icon: '🔧'),
                          ...dynamicCategories.map(
                            (cat) => _buildSkillPill(context, cat, icon: '🏷️'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),

                // CONTENT AREA: SEPARATE FOR TALENT VS CLIENT
                if (isClient && dataService.myCommissions.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Your posted gigs',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDark,
                          ),
                        ),
                        Text(
                          '${dataService.myCommissions.length} live',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildCommissionCards(context, dataService.myCommissions),
                ],
                if (!isClient) ...[
                  // TALENT MODE: Open tasks for talents to apply
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Open Commission Tasks (${commissions.length})',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const Text(
                          'Direct Mutual Payout',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.campusVerifiedGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  _buildCommissionCards(context, commissions),
                ] else ...[
                  // CLIENT MODE: Verified student talents for clients to hire
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Verified Campus Talents (${talents.length})',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const Text(
                          'ID & Campus Verified',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.primaryBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  _buildTalentCards(context, talents),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
                  if (showDashboardRail)
                    SizedBox(
                      width: 292,
                      child: _buildDashboardRail(context, isClient),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _dashboardMetric(String label, String value, IconData icon, Color tint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 17, color: AppTheme.primaryBlue),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, color: AppTheme.textMedium)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardRail(BuildContext context, bool isClient) {
    final incomingTasks = dataService.myCommissions
        .where((task) => task.currentBids > 0)
        .take(4)
        .toList();
    final conversations = dataService.conversations.take(4).toList();

    return Container(
      height: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFF9F7FF),
        border: Border(left: BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _dashboardPanel(
              title: isClient ? 'Incoming bids' : 'Campus activity',
              trailing: isClient ? '${incomingTasks.length}' : '${dataService.commissions.length}',
              child: incomingTasks.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        isClient ? 'New proposals on your gigs will appear here.' : 'Explore open campus projects.',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMedium),
                      ),
                    )
                  : Column(
                      children: incomingTasks.map((task) {
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            radius: 16,
                            backgroundColor: AppTheme.blueLight,
                            child: Icon(Icons.work_outline, size: 16, color: AppTheme.primaryBlue),
                          ),
                          title: Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          subtitle: Text('${task.currentBids} proposal${task.currentBids == 1 ? '' : 's'}',
                              style: const TextStyle(fontSize: 10, color: AppTheme.textMedium)),
                          trailing: const Icon(Icons.chevron_right, size: 18),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TaskBidsScreen(task: task, dataService: dataService),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 14),
            _dashboardPanel(
              title: 'Live chat',
              trailing: '${conversations.length}',
              child: conversations.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Project conversations will show up here.',
                          style: TextStyle(fontSize: 12, color: AppTheme.textMedium)),
                    )
                  : Column(
                      children: conversations.map((conversation) {
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: PhotoPlaceholder.avatar(
                            radius: 16,
                            imageUrl: conversation.otherUserAvatar,
                            icon: Icons.person_outline,
                          ),
                          title: Text(conversation.otherUserName, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          subtitle: Text(conversation.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10, color: AppTheme.textMedium)),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatDetailScreen(
                                conversation: conversation,
                                dataService: dataService,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppTheme.primaryBlue, Color(0xFF9A64F2)]),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.auto_awesome, color: Color(0xFFFFD166), size: 20),
                  SizedBox(height: 9),
                  Text('Make campus work count',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                  SizedBox(height: 5),
                  Text('Build a portfolio, meet collaborators, and grow your reputation.',
                      style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dashboardPanel({required String title, required String trailing, required Widget child}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800))),
              Text(trailing, style: const TextStyle(fontSize: 11, color: AppTheme.primaryBlue, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }

  Widget _buildCommissionCards(BuildContext context, List<CommissionItem> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 720 ? 2 : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 0,
            mainAxisExtent: 355,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) => _buildCommissionCard(context, items[index]),
        );
      },
    );
  }

  Widget _buildTalentCards(BuildContext context, List<UserProfile> talents) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 720 ? 2 : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 0,
            mainAxisExtent: 340,
          ),
          itemCount: talents.length,
          itemBuilder: (context, index) => _buildTalentCard(context, talents[index]),
        );
      },
    );
  }

  Widget _buildSkillPill(
    BuildContext context,
    String category, {
    String? icon,
    bool isIcon = true,
  }) {
    final isSelected = dataService.selectedCategory == category;

    return GestureDetector(
      onTap: () => dataService.setCategory(category),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryBlue : const Color(0xFFCBD5E1),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Text(icon, style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 4),
            ],
            Text(
              category,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : AppTheme.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showApplyDialog(
    BuildContext context,
    CommissionItem item,
  ) async {
    final proposalController = TextEditingController();
    final budgetController = TextEditingController(
      text: item.budget.toStringAsFixed(0),
    );
    final result = await showDialog<(String, double)>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send a proposal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Tell ${item.clientName.split(' ').first} why you are a great fit.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: proposalController,
              autofocus: true,
              maxLines: 4,
              maxLength: 600,
              decoration: const InputDecoration(
                hintText: 'Your approach, experience, and timeline',
              ),
            ),
            TextField(
              controller: budgetController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Your proposed budget (₱)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () {
              final amount = double.tryParse(
                budgetController.text.replaceAll(',', ''),
              );
              if (proposalController.text.trim().isEmpty ||
                  amount == null ||
                  amount <= 0)
                return;
              Navigator.pop(context, (proposalController.text.trim(), amount));
            },
            child: const Text('Send proposal'),
          ),
        ],
      ),
    );
    proposalController.dispose();
    budgetController.dispose();
    if (result == null) return;
    try {
      await dataService.submitBid(
        task: item,
        proposal: result.$1,
        proposedBudget: result.$2,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Proposal sent to the client.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not send your proposal: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Future<void> _openTalentChat(BuildContext context, UserProfile talent) async {
    try {
      final conversation = await dataService.openDirectConversation(talent.id);
      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatDetailScreen(
            conversation: conversation,
            dataService: dataService,
          ),
        ),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not start this chat: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  // Card for Talents to browse and bid on open tasks (all photo placeholders blank)
  Widget _buildCommissionCard(BuildContext context, CommissionItem item) {
    final isMyCommission =
        item.clientId != null && item.clientId == dataService.currentUser.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMyCommission
              ? const Color(0xFFF59E0B)
              : const Color(0xFFE2E8F0),
          width: isMyCommission ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Task Cover Photo — tap opens full-screen viewer when image is present
          GestureDetector(
            onTap: item.coverImageUrl.isNotEmpty
                ? () => ImageViewerDialog.show(
                    context,
                    imageUrl: item.coverImageUrl,
                    title: item.title,
                    caption: item.description,
                  )
                : null,
            child: PhotoPlaceholder.cover(
              height: 110,
              imageUrl: item.coverImageUrl.isNotEmpty
                  ? item.coverImageUrl
                  : null,
              label: '${item.category} Task Preview',
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.blueLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.category.toUpperCase(),
                            style: const TextStyle(
                              color: AppTheme.primaryBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (isMyCommission) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFF59E0B),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star,
                                  size: 12,
                                  color: Color(0xFFB45309),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Your Commission',
                                  style: TextStyle(
                                    color: Color(0xFFB45309),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      '₱${item.budget.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.description,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textMedium,
                    height: 1.35,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                // Client Info with Blank Avatar Placeholder
                Row(
                  children: [
                    PhotoPlaceholder.avatar(
                      radius: 12,
                      imageUrl: item.clientAvatar.isNotEmpty
                          ? item.clientAvatar
                          : null,
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${item.clientName} • ${item.campusName}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textLight,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isMyCommission)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(
                          Icons.mark_chat_unread_outlined,
                          size: 15,
                        ),
                        label: Text(
                          '${item.currentBids} bids',
                          style: const TextStyle(fontSize: 12),
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TaskBidsScreen(
                              task: item,
                              dataService: dataService,
                            ),
                          ),
                        ),
                      )
                    else
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () => _showApplyDialog(context, item),
                        child: const Text(
                          'Apply / Bid',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Card for Clients to browse and hire verified campus talents (all photo placeholders blank)
  Widget _buildTalentCard(BuildContext context, UserProfile talent) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar — tap opens full profile photo viewer
              GestureDetector(
                onTap: talent.avatarUrl.isNotEmpty
                    ? () => ImageViewerDialog.show(
                        context,
                        imageUrl: talent.avatarUrl,
                        title: '${talent.name}, ${talent.age}',
                        caption: '${talent.title} • ${talent.schoolName}',
                      )
                    : null,
                child: PhotoPlaceholder.avatar(
                  radius: 28,
                  imageUrl: talent.avatarUrl.isNotEmpty
                      ? talent.avatarUrl
                      : null,
                  icon: Icons.person_outline,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${talent.name}, ${talent.age}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (talent.isCampusVerified) ...[
                          const SizedBox(width: 4),
                          const VerifiedBadge(size: 14),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      talent.title,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${talent.schoolName} • ${talent.employmentStatus}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMedium,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFFFAD42),
                          size: 14,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          talent.reviewsCount == 0
                              ? 'New talent · No reviews yet'
                              : '${talent.rating.toStringAsFixed(1)} · ${talent.reviewsCount} reviews',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppTheme.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                talent.rateOrBudget,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            talent.bio,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textDark,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          // Talent Skill Chips
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: talent.skillTags.map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  tag,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF475569),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          // Hire Button and Portfolio preview row (tappable!)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: List.generate(3, (i) {
                  final photoUrl =
                      (i < talent.portfolioPhotos.length &&
                          talent.portfolioPhotos[i].isNotEmpty)
                      ? talent.portfolioPhotos[i]
                      : null;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: GestureDetector(
                      onTap: photoUrl != null
                          ? () => ImageViewerDialog.show(
                              context,
                              imageUrl: photoUrl,
                              title: '${talent.name}\'s Work Sample',
                              caption: talent.getCaption(i),
                            )
                          : null,
                      child: PhotoPlaceholder.portfolio(
                        width: 44,
                        height: 44,
                        imageUrl: photoUrl,
                        label: '',
                      ),
                    ),
                  );
                }),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(
                  Icons.handshake_outlined,
                  size: 16,
                  color: Colors.white,
                ),
                label: const Text(
                  'Message',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () => _openTalentChat(context, talent),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
