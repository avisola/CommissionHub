import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../models/commission_item.dart';
import '../../services/app_data_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/photo_placeholder.dart';
import '../../widgets/verified_badge.dart';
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
                onPressed: () {},
              ),
              if (isClient)
                IconButton(
                  icon: const Icon(Icons.add_circle, color: AppTheme.primaryBlue, size: 28),
                  tooltip: 'Post New Commission',
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => PostCommissionModal(dataService: dataService),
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

                // Escrow Vault Transparency Header
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.shield, size: 18, color: AppTheme.escrowVaultGold),
                          const SizedBox(width: 6),
                          Text(
                            'Escrow Vault: \$${dataService.escrowVaultTotal.toStringAsFixed(2)} Locked',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                              color: Color(0xFF92400E),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.campusBadgeBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          '100% Free (0% Fees)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                            color: AppTheme.campusVerifiedGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Skill Category Filter Pills
                SingleChildScrollView(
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
                    ],
                  ),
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
                          'Guaranteed Escrow Payout',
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
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
          // Blank Task Cover Photo Placeholder
          PhotoPlaceholder.cover(
            height: 110,
            label: '${item.category} Task Preview (Placeholder)',
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                    Text(
                      '\$${item.budget.toStringAsFixed(0)}',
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
              // Blank avatar placeholder
              PhotoPlaceholder.avatar(
                radius: 28,
                icon: Icons.person_outline,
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
          // Hire Button and Blank Portfolio row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  PhotoPlaceholder.portfolio(width: 44, height: 44, label: ''),
                  const SizedBox(width: 6),
                  PhotoPlaceholder.portfolio(width: 44, height: 44, label: ''),
                  const SizedBox(width: 6),
                  PhotoPlaceholder.portfolio(width: 44, height: 44, label: ''),
                ],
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
