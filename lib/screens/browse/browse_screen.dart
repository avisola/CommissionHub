import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../models/commission_item.dart';
import '../../services/app_data_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/photo_placeholder.dart';
import '../../widgets/verified_badge.dart';
import '../../widgets/image_viewer_dialog.dart';
import '../post/post_commission_modal.dart';

class BrowseScreen extends StatelessWidget {
  final AppDataService dataService;

  const BrowseScreen({
    super.key,
    required this.dataService,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: dataService,
      builder: (context, _) {
        final isClient = dataService.currentRole == UserRole.client;
        final commissions = dataService.commissions;
        final talents = dataService.talents;

        return Scaffold(
          backgroundColor: AppTheme.backgroundLight,
          drawer: AppDrawer(dataService: dataService),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu, color: AppTheme.textDark, size: 28),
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
                icon: const Icon(Icons.search, color: AppTheme.textDark, size: 24),
                tooltip: 'Search',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Search commissions, skills, and campus talents...'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // DISTINCT MODE BANNER & SWITCHER
                // Ensures talent and client are separate and clear so user is not confused
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                                  if (isClient) dataService.setRole(UserRole.talent);
                                },
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: !isClient ? AppTheme.primaryBlue : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.work_outline,
                                        size: 16,
                                        color: !isClient ? Colors.white : AppTheme.textMedium,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Talent Mode',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: !isClient ? Colors.white : AppTheme.textMedium,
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
                                  if (!isClient) dataService.setRole(UserRole.client);
                                },
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isClient ? AppTheme.primaryBlue : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.business_center_outlined,
                                        size: 16,
                                        color: isClient ? Colors.white : AppTheme.textMedium,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Client Mode',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: isClient ? Colors.white : AppTheme.textMedium,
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
                            color: !isClient ? AppTheme.primaryBlue : const Color(0xFF7C3AED),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              !isClient
                                  ? 'Talent View: Browse open client commissions to apply & earn.'
                                  : 'Client View: Hire verified student talents or post tasks.',
                              style: const TextStyle(fontSize: 12, color: AppTheme.textMedium, fontWeight: FontWeight.w500),
                            ),
                          ),
                          if (isClient)
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                visualDensity: VisualDensity.compact,
                              ),
                              icon: const Icon(Icons.add, size: 16, color: AppTheme.primaryBlue),
                              label: const Text('Post Task', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => PostCommissionModal(dataService: dataService),
                                );
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                const SizedBox(height: 10),

                // Skill Category Filter Pills (includes default + any custom categories)
                Builder(
                  builder: (context) {
                    final defaultCategories = ['Coding', 'Design', 'Tutoring', 'Writing', 'Translation', 'Tech Help'];
                    final dynamicCategories = commissions
                        .map((c) => c.category.trim())
                        .where((cat) => cat.isNotEmpty && !defaultCategories.contains(cat) && cat != 'All Skills')
                        .toSet()
                        .toList();

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
                if (!isClient) ...[
                  // TALENT MODE: Open tasks for talents to apply
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Open Commission Tasks (${commissions.length})',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                        ),
                        const Text(
                          'Direct Mutual Payout',
                          style: TextStyle(fontSize: 11, color: AppTheme.campusVerifiedGreen, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: commissions.length,
                    itemBuilder: (context, index) {
                      final item = commissions[index];
                      return _buildCommissionCard(context, item);
                    },
                  ),
                ] else ...[
                  // CLIENT MODE: Verified student talents for clients to hire
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Verified Campus Talents (${talents.length})',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                        ),
                        const Text(
                          'ID & Campus Verified',
                          style: TextStyle(fontSize: 11, color: AppTheme.primaryBlue, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: talents.length,
                    itemBuilder: (context, index) {
                      final talent = talents[index];
                      return _buildTalentCard(context, talent);
                    },
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSkillPill(BuildContext context, String category, {String? icon, bool isIcon = true}) {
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

  // Card for Talents to browse and bid on open tasks (all photo placeholders blank)
  Widget _buildCommissionCard(BuildContext context, CommissionItem item) {
    final currentUserName = dataService.currentUser.name.trim().toLowerCase();
    final isMyCommission = currentUserName.isNotEmpty && item.clientName.trim().toLowerCase() == currentUserName;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMyCommission ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0),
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
              imageUrl: item.coverImageUrl.isNotEmpty ? item.coverImageUrl : null,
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
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFF59E0B)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.star, size: 12, color: Color(0xFFB45309)),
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
                  style: const TextStyle(fontSize: 12.5, color: AppTheme.textMedium, height: 1.35),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                // Client Info with Blank Avatar Placeholder
                Row(
                  children: [
                    PhotoPlaceholder.avatar(
                      radius: 12,
                      imageUrl: item.clientAvatar.isNotEmpty ? item.clientAvatar : null,
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${item.clientName} • ${item.campusName}',
                        style: const TextStyle(fontSize: 11.5, color: AppTheme.textLight),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isMyCommission)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, size: 14, color: AppTheme.primaryBlue),
                            SizedBox(width: 5),
                            Text(
                              'Posted by You',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textDark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 0,
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Proposal submitted for "${item.title}"!'),
                              backgroundColor: AppTheme.primaryBlue,
                            ),
                          );
                        },
                        child: const Text('Apply / Bid', style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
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
                  imageUrl: talent.avatarUrl.isNotEmpty ? talent.avatarUrl : null,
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
                        const SizedBox(width: 4),
                        const VerifiedBadge(size: 14),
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
                      style: const TextStyle(fontSize: 11, color: AppTheme.textMedium),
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
            style: const TextStyle(fontSize: 12, color: AppTheme.textDark, height: 1.3),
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
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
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
                  final photoUrl = (i < talent.portfolioPhotos.length && talent.portfolioPhotos[i].isNotEmpty)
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
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.handshake_outlined, size: 16, color: Colors.white),
                label: const Text('Hire / Message', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Contacted ${talent.name}! Message opened in Messages tab.'),
                      backgroundColor: AppTheme.primaryBlue,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
