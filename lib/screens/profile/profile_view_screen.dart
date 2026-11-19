import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../services/app_data_service.dart';
import '../../widgets/photo_placeholder.dart';
import '../../widgets/verified_badge.dart';
import '../auth/sign_in_screen.dart';
import 'edit_profile_screen.dart';

class ProfileViewScreen extends StatelessWidget {
  final AppDataService dataService;

  const ProfileViewScreen({
    super.key,
    required this.dataService,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: dataService,
      builder: (context, _) {
        final user = dataService.currentUser;
        final isTalent = user.role == UserRole.talent;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: Text(
              isTalent ? 'Talent Profile' : 'Client Profile',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            actions: [
              // Mode switcher in profile
              TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: AppTheme.blueLight,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                ),
                icon: const Icon(Icons.swap_horiz, size: 16, color: AppTheme.primaryBlue),
                label: Text(
                  isTalent ? 'Switch to Client' : 'Switch to Talent',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue),
                ),
                onPressed: () {
                  dataService.toggleRole();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Switched to ${!isTalent ? "Talent" : "Client"} Mode!'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.logout, color: AppTheme.textDark, size: 22),
                tooltip: 'Sign Out',
                onPressed: () {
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
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Identity Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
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
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Blank photo placeholder for avatar
                          PhotoPlaceholder.avatar(
                            radius: 36,
                            icon: Icons.person_outline,
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Photo placeholder left blank for database connection.'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        '${user.name}, ${user.age}',
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.textDark,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const VerifiedBadge(size: 16),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user.title,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primaryBlue,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isTalent ? const Color(0xFFEFF6FF) : const Color(0xFFFAF5FF),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isTalent ? const Color(0xFFBFDBFE) : const Color(0xFFE9D5FF),
                                    ),
                                  ),
                                  child: Text(
                                    isTalent ? '🎓 Verified Campus Talent' : '💼 Verified Client / Requester',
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
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Color(0xFFF1F5F9)),
                      const SizedBox(height: 12),

                      // Key details row: Birthday, School, Employment Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildDetailItem(Icons.cake_outlined, 'Birthday', user.birthday),
                          _buildDetailItem(Icons.star_outline, 'Escrow Rating', '${user.rating} (${user.reviewsCount})'),
                          _buildDetailItem(Icons.payments_outlined, isTalent ? 'Rate' : 'Budget', user.rateOrBudget),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // EDUCATION & SCHOOL DETAILS CARD
                _buildCard(
                  title: 'Education & Institution',
                  icon: Icons.school_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.blueLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.account_balance, color: AppTheme.primaryBlue, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'School / University (Required)',
                                  style: TextStyle(fontSize: 11, color: AppTheme.textMedium),
                                ),
                                Text(
                                  user.schoolName.isNotEmpty ? user.schoolName : 'Batangas State University',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.campusBadgeBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Campus Verified 🛡️',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.campusVerifiedGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.menu_book, color: Color(0xFF475569), size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'School Level',
                                  style: TextStyle(fontSize: 11, color: AppTheme.textMedium),
                                ),
                                Text(
                                  user.schoolLevel.isNotEmpty ? user.schoolLevel : 'College / University',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // WORKING / EMPLOYMENT STATUS CARD
                _buildCard(
                  title: 'Employment & Working Status',
                  icon: Icons.work_outline,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.work_history, color: Color(0xFFD97706), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Current Working Status',
                              style: TextStyle(fontSize: 11, color: AppTheme.textMedium),
                            ),
                            Text(
                              user.employmentStatus.isNotEmpty ? user.employmentStatus : 'Working Student',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ABOUT ME SECTION (INTERESTS & CUSTOM ADDITIONS)
                _buildCard(
                  title: 'About Me & Interests',
                  icon: Icons.favorite_border,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.bio,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Interests & Focus Areas:',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.textMedium),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: user.aboutMeInterests.map((interest) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Text(
                              interest,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textDark,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ID VERIFICATION STATUS CARD
                _buildCard(
                  title: 'ID Verification Details',
                  icon: Icons.badge_outlined,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.check_circle, color: AppTheme.campusVerifiedGreen, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                user.idVerification.idType,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFBBF7D0)),
                            ),
                            child: const Text(
                              'Verified & Escrow Ready',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.campusVerifiedGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'ID Number: ${user.idVerification.idNumber.isNotEmpty ? user.idVerification.idNumber : "BSU-2024-81923"}',
                          style: const TextStyle(fontSize: 12.5, color: AppTheme.textMedium),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: PhotoPlaceholder.idUpload(
                              label: 'Front ID Placeholder',
                              isUploaded: true,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: PhotoPlaceholder.idUpload(
                              label: 'Back ID Placeholder',
                              isUploaded: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // PORTFOLIO PHOTOS (BLANK PLACEHOLDERS)
                _buildCard(
                  title: 'Portfolio & Work Samples',
                  icon: Icons.image_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'All photo slots are left blank until database connection.',
                        style: TextStyle(fontSize: 12, color: AppTheme.textLight),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          PhotoPlaceholder.portfolio(label: 'Sample 1'),
                          const SizedBox(width: 10),
                          PhotoPlaceholder.portfolio(label: 'Sample 2'),
                          const SizedBox(width: 10),
                          PhotoPlaceholder.portfolio(label: 'Sample 3'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Edit Profile Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E293B),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.white),
                    label: const Text(
                      'Edit Profile Information',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditProfileScreen(dataService: dataService),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppTheme.primaryBlue),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: AppTheme.textLight),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppTheme.textDark),
        ),
      ],
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
