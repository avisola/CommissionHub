import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/user_profile.dart';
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
                              color: AppTheme.textMedium,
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

                  // Navigation Items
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
                    onTap: () => Navigator.pop(context),
                  ),
                  _buildMenuItem(
                    icon: Icons.history,
                    iconColor: Colors.blue.shade700,
                    title: 'Completed Escrow Contracts',
                    onTap: () => Navigator.pop(context),
                  ),
                  _buildMenuItem(
                    icon: Icons.school_outlined,
                    iconColor: AppTheme.campusVerifiedGreen,
                    title: 'Campus Network (${user.schoolName})',
                    onTap: () => Navigator.pop(context),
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
                  _buildCategoryItem('💻 Coding', dataService),
                  _buildCategoryItem('🎨 Design', dataService),
                  _buildCategoryItem('📚 Tutoring', dataService),
                  _buildCategoryItem('✍️ Writing', dataService),
                  _buildCategoryItem('🌐 Translation', dataService),
                  _buildCategoryItem('🔧 Tech Help', dataService),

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

            // Bottom 100% Free Transparent Notice
            Container(
              padding: const EdgeInsets.all(16),
              color: const Color(0xFFF8FAFC),
              child: Row(
                children: [
                  const Icon(Icons.verified_user, color: AppTheme.primaryBlue, size: 20),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'CommissionHub is 100% Free.\nBlank photo placeholders for DB connection.',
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

  Widget _buildCategoryItem(String label, AppDataService service) {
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
}
