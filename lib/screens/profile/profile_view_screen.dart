import 'package:material_ui/material_ui.dart';
import '../../theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../services/app_data_service.dart';
import '../../widgets/photo_placeholder.dart';
import '../../widgets/verified_badge.dart';
import '../../widgets/image_viewer_dialog.dart';
import '../../services/supabase_service.dart';
import 'edit_profile_screen.dart';

class ProfileViewScreen extends StatelessWidget {
  final AppDataService dataService;

  const ProfileViewScreen({
    super.key,
    required this.dataService,
  });

  Future<bool> _saveProfile(BuildContext context, Map<String, dynamic> profile) async {
    try {
      await SupabaseService().saveProfile(profile);
      return true;
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Profile could not be saved: $error'), backgroundColor: Colors.red.shade700),
        );
      }
      return false;
    }
  }

  Future<void> _uploadIdentityDocuments(BuildContext context) async {
    final service = SupabaseService();
    final frontBytes = await service.pickImage();
    if (frontBytes == null || !context.mounted) return;
    final backBytes = await service.pickImage();
    if (backBytes == null || !context.mounted) return;

    try {
      final paths = await service.uploadIdentityDocuments(
        frontBytes: frontBytes,
        backBytes: backBytes,
      );
      await dataService.savePrivateIdentityDocuments(paths);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ID documents saved to your private account storage.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ID documents could not be uploaded: $error'), backgroundColor: Colors.red.shade700),
        );
      }
    }
  }

  Future<void> _uploadAvatar(BuildContext context) async {
    final bytes = await SupabaseService().pickImage();
    if (bytes == null || !context.mounted) return;
    dataService.setAvatarLocalBytes(bytes);
    try {
      final filename = 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final url = await SupabaseService().uploadImage(
        bucketName: 'avatars',
        filePath: SupabaseService().userImagePath(filename),
        bytes: bytes,
      );
      final saved = await _saveProfile(context, {
        'full_name': dataService.currentUser.name,
        'avatar_url': url,
      });
      if (!saved) {
        dataService.clearAvatarLocalBytes();
        return;
      }
      dataService.currentUser = dataService.currentUser.copyWith(avatarUrl: url);
      dataService.notifyDataChanged();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile photo saved to your account.'),
            backgroundColor: AppTheme.primaryBlue,
          ),
        );
      }
    } catch (error) {
      dataService.clearAvatarLocalBytes();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile photo could not be saved: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Future<void> _removePortfolioItem(BuildContext context, int index) async {
    final photos = List<String>.from(dataService.currentUser.portfolioPhotos);
    final captions = List<String>.from(dataService.currentUser.portfolioCaptions);
    while (photos.length <= index) {
      photos.add('');
    }
    while (captions.length <= index) {
      captions.add('');
    }
    photos[index] = '';
    captions[index] = '';
    final saved = await _saveProfile(context, {
      'full_name': dataService.currentUser.name,
      'portfolio_urls': photos,
      'portfolio_captions': captions,
    });
    if (!saved) return;
    dataService.removePortfolioItem(index);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Portfolio sample removed.')),
      );
    }
  }

  Future<void> _showEditCaptionDialog(
    BuildContext context,
    int index,
    String currentCaption,
  ) async {
    final controller = TextEditingController(text: currentCaption);
    final newCaption = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Edit Sample Prompt / Caption', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add a description or prompt for this work sample (e.g. project highlights or inspiration):',
              style: TextStyle(fontSize: 12.5, color: AppTheme.textMedium),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'e.g. Hopefully you\'re also really into RESIDENT EVILLLLLL',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save Caption', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (newCaption != null) {
      dataService.setPortfolioCaption(index, newCaption);
      final saved = await _saveProfile(context, {
        'full_name': dataService.currentUser.name,
        'portfolio_captions': dataService.currentUser.portfolioCaptions,
      });
      if (!saved) return;
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Caption updated successfully!'),
            backgroundColor: AppTheme.primaryBlue,
          ),
        );
      }
    }
  }

  Future<void> _handleUploadOrReplacePortfolio(
    BuildContext context,
    int index, {
    bool isNew = false,
  }) async {
    final bytes = await SupabaseService().pickImage();
    if (bytes == null) return;

    // Prompt for caption right after picking image
    String caption = dataService.getPortfolioCaption(index);
    if (context.mounted) {
      final controller = TextEditingController(
        text: caption.isNotEmpty ? caption : 'Featured Project #${index + 1}',
      );
      final enteredCaption = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            isNew ? 'Add Sample Prompt & Caption' : 'Update Sample Caption',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Give this photo a caption or prompt description (just like prompt cards):',
                style: TextStyle(fontSize: 12.5, color: AppTheme.textMedium),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'e.g. Hopefully you\'re also really into RESIDENT EVILLLLLL',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Skip / Default'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Save & Display', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
      if (enteredCaption != null && enteredCaption.isNotEmpty) {
        caption = enteredCaption;
      }
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Text('Sample #${index + 1} displayed! Uploading to Supabase...'),
            ],
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    }

    try {
      final filename = 'portfolio_${DateTime.now().millisecondsSinceEpoch}_$index.jpg';
      final url = await SupabaseService().uploadImage(
        bucketName: 'portfolio',
        filePath: SupabaseService().userImagePath(filename),
        bytes: bytes,
      );
      final updatedList = List<String>.from(dataService.currentUser.portfolioPhotos);
      while (updatedList.length <= index) {
        updatedList.add('');
      }
      updatedList[index] = url;
      final captions = List<String>.from(
        dataService.currentUser.portfolioCaptions,
      );
      while (captions.length <= index) {
        captions.add('');
      }
      captions[index] = caption;
      final saved = await _saveProfile(context, {
        'full_name': dataService.currentUser.name,
        'portfolio_urls': updatedList,
        'portfolio_captions': captions,
      });
      if (!saved) return;
      dataService.currentUser = dataService.currentUser.copyWith(
        portfolioPhotos: updatedList,
        portfolioCaptions: captions,
      );
      dataService.setPortfolioBytes(index, bytes);
      dataService.setPortfolioCaption(index, caption);
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sample #${index + 1} saved to your profile.'),
            backgroundColor: AppTheme.primaryBlue,
          ),
        );
      }
    } catch (error) {
      dataService.clearPortfolioBytes(index);
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Portfolio sample could not be saved: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: dataService,
      builder: (context, _) {
        final user = dataService.currentUser;
        final isTalent = user.role == UserRole.talent;

        final hasAvatar = (user.avatarUrl.isNotEmpty || dataService.avatarLocalBytes != null);

        // Gather existing portfolio indices (either in localBytes or in portfolioPhotos)
        final List<int> activeIndices = [];
        final maxCount = user.portfolioPhotos.length > 4 ? user.portfolioPhotos.length : 4;
        for (int i = 0; i < maxCount; i++) {
          final hasPhoto = (i < user.portfolioPhotos.length && user.portfolioPhotos[i].isNotEmpty);
          final hasBytes = dataService.getPortfolioBytes(i) != null;
          if (hasPhoto || hasBytes) {
            activeIndices.add(i);
          }
        }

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
                onPressed: () async {
                  await dataService.signOut();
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
                if (!user.isCampusVerified)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppTheme.blueLight,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.blueBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Campus verification',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Your ID files are stored privately and only available to your account.',
                          style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () => _uploadIdentityDocuments(context),
                          icon: const Icon(Icons.verified_user_outlined),
                          label: const Text('Upload ID documents'),
                        ),
                      ],
                    ),
                  ),
                // Top Identity Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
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
                          // Avatar: Tap views whole picture, camera badge uploads new
                          Stack(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  if (hasAvatar) {
                                    // Tapping existing avatar opens full-screen viewer!
                                    ImageViewerDialog.show(
                                      context,
                                      imageUrl: user.avatarUrl,
                                      imageBytes: dataService.avatarLocalBytes,
                                      title: '${user.name}\'s Profile Photo',
                                      caption: '${user.title} • ${user.schoolName}',
                                      onChangePhoto: () {
                                        Navigator.pop(context);
                                        _uploadAvatar(context);
                                      },
                                    );
                                  } else {
                                    _uploadAvatar(context);
                                  }
                                },
                                child: PhotoPlaceholder.avatar(
                                  radius: 36,
                                  imageUrl: user.avatarUrl,
                                  imageBytes: dataService.avatarLocalBytes,
                                  icon: Icons.person_outline,
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () => _uploadAvatar(context),
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: const BoxDecoration(
                                      color: AppTheme.primaryBlue,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.camera_alt, size: 13, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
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

                      // Key details row: Birthday, Rating, Rate/Budget
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildDetailItem(Icons.cake_outlined, 'Birthday', user.birthday),
                          _buildDetailItem(Icons.star_outline, 'Campus Rating', '${user.rating} (${user.reviewsCount})'),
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
                const SizedBox(height: 20),

                // PORTFOLIO & WORK SAMPLES SHOWCASE (PROMPT CARDS & FULL VIEW)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.collections_outlined, size: 20, color: AppTheme.primaryBlue),
                        SizedBox(width: 8),
                        Text(
                          'Portfolio & Work Samples',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        backgroundColor: AppTheme.blueLight,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      ),
                      icon: const Icon(Icons.add_photo_alternate_outlined, size: 16, color: AppTheme.primaryBlue),
                      label: const Text(
                        'Add Sample',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue),
                      ),
                      onPressed: () {
                        // Find next available slot
                        int nextSlot = 0;
                        while (activeIndices.contains(nextSlot)) {
                          nextSlot++;
                        }
                        _handleUploadOrReplacePortfolio(context, nextSlot, isNew: true);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Tap any photo below to inspect the full picture in zoomable high definition. You can customize the caption and prompt on each piece.',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
                ),
                const SizedBox(height: 14),

                // Display work sample cards
                if (activeIndices.isEmpty)
                  // Clean empty state
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.photo_library_outlined, size: 36, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'No Portfolio Samples Yet',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Showcase your best drawings, code screenshots, UI designs, or photos with custom captions.',
                          style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue,
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.add, size: 18, color: Colors.white),
                          label: const Text(
                            'Add Your First Work Sample',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          onPressed: () => _handleUploadOrReplacePortfolio(context, 0, isNew: true),
                        ),
                      ],
                    ),
                  )
                else
                  ...activeIndices.map((i) {
                    final photoUrl = (i < user.portfolioPhotos.length && user.portfolioPhotos[i].isNotEmpty)
                        ? user.portfolioPhotos[i]
                        : null;
                    final localBytes = dataService.getPortfolioBytes(i);
                    final caption = dataService.getPortfolioCaption(i);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Top Prompt / Caption Card (Inspired by Hinge/social showcase cards)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                              border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.format_quote, size: 15, color: AppTheme.primaryBlue),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Work Sample #${i + 1} • Prompt',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.primaryBlue,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        caption.isNotEmpty
                                            ? caption
                                            : (i == 0
                                                ? 'Hopefully you\'re also really into RESIDENT EVILLLLLL'
                                                : 'Tap the edit icon to add your custom caption...'),
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: caption.isNotEmpty || i == 0
                                              ? AppTheme.textDark
                                              : AppTheme.textMedium,
                                          fontStyle: caption.isNotEmpty || i == 0 ? FontStyle.normal : FontStyle.italic,
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_note, color: AppTheme.primaryBlue, size: 24),
                                  tooltip: 'Edit Caption',
                                  onPressed: () => _showEditCaptionDialog(
                                    context,
                                    i,
                                    caption.isNotEmpty
                                        ? caption
                                        : (i == 0 ? 'Hopefully you\'re also really into RESIDENT EVILLLLLL' : ''),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // 2. Picture Container: TAP OPENS FULL-SCREEN VIEWER!
                          GestureDetector(
                            onTap: () {
                              // Tapping the picture opens the whole picture in full-screen zoomable lightbox!
                              ImageViewerDialog.show(
                                context,
                                imageUrl: photoUrl,
                                imageBytes: localBytes,
                                title: 'Work Sample #${i + 1}',
                                caption: caption.isNotEmpty
                                    ? caption
                                    : (i == 0 ? 'Hopefully you\'re also really into RESIDENT EVILLLLLL' : ''),
                                onEditCaption: () {
                                  Navigator.pop(context);
                                  _showEditCaptionDialog(
                                    context,
                                    i,
                                    caption.isNotEmpty
                                        ? caption
                                        : (i == 0 ? 'Hopefully you\'re also really into RESIDENT EVILLLLLL' : ''),
                                  );
                                },
                                onChangePhoto: () {
                                  Navigator.pop(context);
                                  _handleUploadOrReplacePortfolio(context, i);
                                },
                                onDelete: () {
                                  Navigator.pop(context);
                                  _removePortfolioItem(context, i);
                                },
                              );
                            },
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),
                                  child: Container(
                                    width: double.infinity,
                                    height: 340,
                                    color: const Color(0xFF0F172A),
                                    child: localBytes != null
                                        ? Image.memory(
                                            localBytes,
                                            width: double.infinity,
                                            height: 340,
                                            fit: BoxFit.cover,
                                          )
                                        : (photoUrl != null
                                            ? Image.network(
                                                photoUrl,
                                                width: double.infinity,
                                                height: 340,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, _, _) => const Center(
                                                  child: Icon(Icons.broken_image, size: 48, color: Colors.white54),
                                                ),
                                              )
                                            : const Center(
                                                child: Icon(Icons.photo, size: 48, color: Colors.white54),
                                              )),
                                  ),
                                ),

                                // Bottom-left: Tap helper badge
                                Positioned(
                                  bottom: 12,
                                  left: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.65),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.zoom_in, color: Colors.white, size: 14),
                                        SizedBox(width: 4),
                                        Text(
                                          'Tap to view whole picture',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // Top-right: Action buttons (Replace / Delete)
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: Row(
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.55),
                                          shape: BoxShape.circle,
                                        ),
                                        child: IconButton(
                                          icon: const Icon(Icons.replay, color: Colors.white, size: 18),
                                          tooltip: 'Change / Replace Photo',
                                          onPressed: () => _handleUploadOrReplacePortfolio(context, i),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.55),
                                          shape: BoxShape.circle,
                                        ),
                                        child: IconButton(
                                          icon: const Icon(Icons.delete_outline, color: Colors.white, size: 18),
                                          tooltip: 'Delete Sample',
                                          onPressed: () =>
                                              _removePortfolioItem(context, i),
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
                    );
                  }),

                const SizedBox(height: 12),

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
            color: Colors.black.withValues(alpha: 0.015),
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
