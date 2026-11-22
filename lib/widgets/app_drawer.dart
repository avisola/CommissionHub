import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/user_profile.dart';
import '../models/commission_item.dart';
import '../services/app_data_service.dart';
import '../screens/post/post_commission_modal.dart';
import '../screens/auth/sign_in_screen.dart';
import '../screens/auth/sign_up_screen.dart';
import 'photo_placeholder.dart';

class AppDrawer extends StatelessWidget {
  final AppDataService dataService;

  const AppDrawer({
    super.key,
    required this.dataService,
  });

  @override
  Widget build(BuildContext context) {
    final user = dataService.currentUser;
    final isTalent = user.role == UserRole.talent;

    // Collect default and any dynamic custom categories from active commissions
    final defaultCategories = ['Coding', 'Design', 'Tutoring', 'Writing', 'Translation', 'Tech Help'];
    final dynamicCategories = dataService.commissions
        .map((c) => c.category.trim())
        .where((cat) => cat.isNotEmpty && !defaultCategories.contains(cat) && cat != 'All Skills')
        .toSet()
        .toList();

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  // User Profile Header Card with blank photo placeholder
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        PhotoPlaceholder.avatar(
                          radius: 22,
                          imageUrl: user.avatarUrl,
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              Text(
                                '${user.schoolName} • ${user.employmentStatus}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppTheme.textMedium,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isTalent ? AppTheme.blueLight : const Color(0xFFFAF5FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isTalent ? 'Talent' : 'Client',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isTalent ? AppTheme.primaryBlue : Colors.deepPurple,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Mode Switcher in Drawer
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isTalent ? Icons.school_outlined : Icons.business_outlined,
                              size: 18,
                              color: AppTheme.primaryBlue,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isTalent ? 'Talent Mode Active' : 'Client Mode Active',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () {
                            dataService.toggleRole();
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Switched to ${!isTalent ? "Talent" : "Client"} Mode!'),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          child: Text(
                            isTalent ? 'Switch to Client' : 'Switch to Talent',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Post Commission Card
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => PostCommissionModal(dataService: dataService),
                      );
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F2F5),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryBlue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add, color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Post New Commission Task',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Functional Navigation Items
                  _buildMenuItem(
                    icon: Icons.account_circle_outlined,
                    iconColor: AppTheme.primaryBlue,
                    title: 'Sign In / Sign Up Flow',
                    subtitle: 'Test onboarding screens',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SignUpScreen(dataService: dataService),
                        ),
                      );
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.shield_outlined,
                    iconColor: AppTheme.campusVerifiedGreen,
                    title: 'ID Verification Status',
                    subtitle: 'Student ID & National ID',
                    onTap: () {
                      Navigator.pop(context);
                      _showIdVerificationDialog(context, user);
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.history,
                    iconColor: AppTheme.primaryBlue,
                    title: 'Your Commissions & Contracts',
                    subtitle: 'Manage your posted tasks',
                    onTap: () {
                      Navigator.pop(context);
                      _showCommissionsDialog(context, dataService);
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.school_outlined,
                    iconColor: AppTheme.campusVerifiedGreen,
                    title: 'Campus Network (${user.schoolName})',
                    subtitle: 'Batangas State University Hub',
                    onTap: () {
                      Navigator.pop(context);
                      _showCampusNetworkDialog(context, user, dataService);
                    },
                  ),

                  // Skill Categories Section
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    child: Text(
                      'Skill Categories',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textMedium,
                      ),
                    ),
                  ),
                  _buildCategoryItem(context, '💻 Coding', dataService),
                  _buildCategoryItem(context, '🎨 Design', dataService),
                  _buildCategoryItem(context, '📚 Tutoring', dataService),
                  _buildCategoryItem(context, '✍️ Writing', dataService),
                  _buildCategoryItem(context, '🌐 Translation', dataService),
                  _buildCategoryItem(context, '🔧 Tech Help', dataService),
                  ...dynamicCategories.map(
                    (cat) => _buildCategoryItem(context, '🏷️ $cat', dataService),
                  ),

                  const Divider(height: 28),

                  // Sign Out
                  ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    leading: const Icon(Icons.logout, color: Colors.redAccent, size: 22),
                    title: const Text(
                      'Sign Out',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.redAccent,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      dataService.signOut();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SignInScreen(dataService: dataService),
                        ),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),

            // Bottom campus info notice
            Container(
              padding: const EdgeInsets.all(16),
              color: const Color(0xFFF8FAFC),
              child: const Row(
                children: [
                  Icon(Icons.verified_user, color: AppTheme.primaryBlue, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'CommissionHub • Batangas State University\nSafe & verified campus student commission marketplace.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMedium,
                        fontWeight: FontWeight.w500,
                      ),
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

  Widget _buildCategoryItem(BuildContext context, String label, AppDataService service) {
    final cleanCategory = label.split(' ').sublist(1).join(' ');
    final isSelected = service.selectedCategory == cleanCategory;

    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? AppTheme.primaryBlue : AppTheme.textDark,
        ),
      ),
      trailing: isSelected ? const Icon(Icons.check, size: 16, color: AppTheme.primaryBlue) : null,
      onTap: () {
        Navigator.pop(context);
        service.setCategory(cleanCategory);
      },
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppTheme.textDark,
        ),
      ),
      subtitle: subtitle != null
          ? Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textLight))
          : null,
      onTap: onTap,
    );
  }

  // DIALOG 1: ID Verification Status
  void _showIdVerificationDialog(BuildContext context, UserProfile user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        contentPadding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.verified, color: AppTheme.campusVerifiedGreen, size: 22),
            ),
            const SizedBox(width: 10),
            const Text(
              'ID Verification Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.school, size: 18, color: AppTheme.primaryBlue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          user.schoolName,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('VERIFIED', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.campusVerifiedGreen)),
                      ),
                    ],
                  ),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Student ID / SR-Code:', style: TextStyle(fontSize: 12, color: AppTheme.textMedium)),
                      Text(
                        user.idVerification.idNumber.isNotEmpty ? user.idVerification.idNumber : 'BSU-2022-83910',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('National ID Status:', style: TextStyle(fontSize: 12, color: AppTheme.textMedium)),
                      Text('Validated (PhilSys)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.campusVerifiedGreen)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Your campus identity is fully verified. You can post commission tasks, apply to student projects, and receive direct payments safely.',
              style: TextStyle(fontSize: 12, color: AppTheme.textMedium, height: 1.4),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // DIALOG 2: Your Commissions & Completed Contracts
  void _showCommissionsDialog(BuildContext context, AppDataService service) {
    final user = service.currentUser;
    final userCommissions = service.commissions.where((c) {
      return user.name.isNotEmpty && c.clientName.trim().toLowerCase() == user.name.trim().toLowerCase();
    }).toList();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        contentPadding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.history, color: AppTheme.primaryBlue, size: 22),
            ),
            const SizedBox(width: 10),
            const Text(
              'Your Commissions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: userCommissions.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.assignment_outlined, size: 48, color: Color(0xFFCBD5E1)),
                      const SizedBox(height: 12),
                      const Text(
                        'No Commissions Posted Yet',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Post your first commission task to connect with campus talents!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.add, size: 16, color: Colors.white),
                        label: const Text('Post a Commission (₱)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        onPressed: () {
                          Navigator.pop(ctx);
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => PostCommissionModal(dataService: service),
                          );
                        },
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: userCommissions.length,
                  itemBuilder: (context, i) {
                    final item = userCommissions[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppTheme.blueLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item.category.toUpperCase(),
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue),
                                ),
                              ),
                              Text(
                                '₱${item.budget.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.title,
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.description,
                            style: const TextStyle(fontSize: 11.5, color: AppTheme.textMedium),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Deadline: ${item.deadline}', style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text('OPEN', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // DIALOG 3: Campus Network
  void _showCampusNetworkDialog(BuildContext context, UserProfile user, AppDataService service) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        contentPadding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        title: const Row(
          children: [
            Icon(Icons.school, color: AppTheme.campusVerifiedGreen, size: 24),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Campus Network Hub',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Batangas State University',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'The National Engineering University • Active Campus Hub',
                    style: TextStyle(fontSize: 11.5, color: AppTheme.textMedium),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Connected Campuses:',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppTheme.textDark),
            ),
            const SizedBox(height: 6),
            const Text('• Pablo Borbon (Main I)\n• Alangilan (Main II)\n• Lipa City Campus\n• JPLPC Malvar\n• ARASOF Nasugbu\n• Rosario & San Juan Campuses',
                style: TextStyle(fontSize: 11.5, color: AppTheme.textMedium, height: 1.45)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.people_outline, size: 16, color: AppTheme.primaryBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${service.talents.length + 1} Verified Students • ${service.commissions.length} Open Commissions',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textDark),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              service.setCategory('All Skills');
            },
            child: const Text('View All Campus Gigs'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
