import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../services/app_data_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/photo_placeholder.dart';
import '../../widgets/image_viewer_dialog.dart';
import '../main_screen.dart';
import 'phone_auth_screen.dart';

class CreateProfileScreen extends StatefulWidget {
  final AppDataService dataService;
  final String? email;
  final String? phone;
  final String? password;
  final String fullName;
  final int age;
  final String birthday;
  final String idType;
  final String idNumber;
  final Uint8List? idFrontBytes;
  final Uint8List? idBackBytes;
  final UserRole role;
  final List<String> interests;

  const CreateProfileScreen({
    super.key,
    required this.dataService,
    required this.email,
    required this.phone,
    required this.password,
    required this.fullName,
    required this.age,
    required this.birthday,
    required this.idType,
    required this.idNumber,
    required this.idFrontBytes,
    required this.idBackBytes,
    required this.role,
    required this.interests,
  });

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // Required School / University name
  final _schoolNameController = TextEditingController(
    text: 'Batangas State University',
  );
  final _titleController = TextEditingController(
    text: 'Flutter & UI/UX Developer',
  );
  final _bioController = TextEditingController(
    text: 'Student at Batangas State University. Passionate about software development, UI design, and verified campus commissions.',
  );
  final _rateController = TextEditingController(text: '₱350/hr');

  // Supabase Avatar Upload State
  Uint8List? _avatarBytes;
  String _uploadedAvatarUrl = '';
  bool _isUploadingAvatar = false;
  bool _isSavingProfile = false;

  // Supabase Portfolio Upload State
  final List<Uint8List?> _portfolioBytesList = [null, null, null];
  final List<String> _portfolioUrls = ['', '', ''];
  final List<String> _portfolioCaptions = ['', '', ''];

  // School Levels
  final List<Map<String, dynamic>> _schoolLevels = [
    {'name': 'College / University', 'icon': Icons.account_balance_outlined},
    {'name': 'Senior High School', 'icon': Icons.school_outlined},
    {'name': 'Junior High School', 'icon': Icons.menu_book_outlined},
    {'name': 'Elementary', 'icon': Icons.child_care_outlined},
    {'name': 'Vocational / Technical', 'icon': Icons.handyman_outlined},
    {'name': 'Graduate / Post-Graduate', 'icon': Icons.psychology_outlined},
  ];

  late String _selectedSchoolLevel;

  // Working / Employment Status
  final List<Map<String, dynamic>> _employmentStatuses = [
    {'name': 'Student', 'icon': Icons.school},
    {'name': 'Working Student', 'icon': Icons.work_history_outlined},
    {'name': 'Employed Full-Time', 'icon': Icons.business_center_outlined},
    {'name': 'Employed Part-Time', 'icon': Icons.timelapse_outlined},
    {
      'name': 'Self-Employed / Freelancer',
      'icon': Icons.laptop_chromebook_outlined,
    },
    {'name': 'Seeking Opportunities', 'icon': Icons.person_search_outlined},
  ];

  late String _selectedEmploymentStatus;

  @override
  void initState() {
    super.initState();
    _selectedSchoolLevel = _schoolLevels[0]['name'];
    _selectedEmploymentStatus =
        _employmentStatuses[1]['name']; // Working Student
  }

  @override
  void dispose() {
    _schoolNameController.dispose();
    _titleController.dispose();
    _bioController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  Future<void> _handleUploadAvatar() async {
    final bytes = await SupabaseService().pickImage();
    if (bytes != null) {
      setState(() {
        _avatarBytes = bytes;
        _isUploadingAvatar = true;
      });

      final filename = 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final url = await SupabaseService().uploadImage(
        bucketName: 'avatars',
        filePath: filename,
        bytes: bytes,
      );

      setState(() {
        _isUploadingAvatar = false;
        _uploadedAvatarUrl = url ?? '';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile photo uploaded to Supabase Storage!'),
            backgroundColor: AppTheme.primaryBlue,
          ),
        );
      }
    }
  }

  Future<void> _handleUploadPortfolio(int index) async {
    final bytes = await SupabaseService().pickImage();
    if (bytes == null) return;

    // Prompt for a caption
    String caption = '';
    if (mounted) {
      final controller = TextEditingController(
        text: 'Featured Project #${index + 1}',
      );
      final entered = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Add a Caption / Prompt',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLines: 2,
            decoration: InputDecoration(
              hintText:
                  'e.g. Hopefully you\'re also really into RESIDENT EVILLLLLL',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Skip'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text(
                'Save',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
      caption = entered ?? '';
    }

    setState(() {
      _portfolioBytesList[index] = bytes;
      _portfolioCaptions[index] = caption;
    });

    final filename =
        'portfolio_${index}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final url = await SupabaseService().uploadImage(
      bucketName: 'portfolio',
      filePath: filename,
      bytes: bytes,
    );

    if (url != null) {
      setState(() {
        _portfolioUrls[index] = url;
      });
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Portfolio sample ${index + 1} uploaded to Supabase!'),
          backgroundColor: AppTheme.primaryBlue,
        ),
      );
    }
  }

  Future<void> _finishProfile() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isSavingProfile)
      return;
    setState(() => _isSavingProfile = true);

    final validPortfolioUrls = _portfolioUrls
        .where((u) => u.isNotEmpty)
        .toList();

    widget.dataService.completeProfile(
      schoolLevel: _selectedSchoolLevel,
      schoolName: _schoolNameController.text.trim(),
      employmentStatus: _selectedEmploymentStatus,
      title: _titleController.text.trim(),
      bio: _bioController.text.trim(),
      rateOrBudget: _rateController.text.trim(),
      portfolioPhotos: validPortfolioUrls.isNotEmpty
          ? validPortfolioUrls
          : null,
    );

    // Cache local bytes and captions for instant rendering
    if (_avatarBytes != null) {
      widget.dataService.setAvatarLocalBytes(_avatarBytes!);
    }
    for (int i = 0; i < _portfolioBytesList.length; i++) {
      if (_portfolioBytesList[i] != null) {
        widget.dataService.setPortfolioBytes(i, _portfolioBytesList[i]!);
      }
      if (_portfolioCaptions[i].isNotEmpty) {
        widget.dataService.setPortfolioCaption(i, _portfolioCaptions[i]);
      }
    }

    if (_uploadedAvatarUrl.isNotEmpty) {
      widget.dataService.currentUser = widget.dataService.currentUser.copyWith(
        avatarUrl: _uploadedAvatarUrl,
      );
      widget.dataService.notifyDataChanged();
    }

    final profile = {
      'full_name': widget.fullName,
      'age': widget.age,
      'birthday': widget.birthday,
      'role': widget.role == UserRole.talent ? 'talent' : 'client',
      'avatar_url': _uploadedAvatarUrl,
      'school_level': _selectedSchoolLevel,
      'school_name': _schoolNameController.text.trim(),
      'employment_status': _selectedEmploymentStatus,
      'title': _titleController.text.trim(),
      'bio': _bioController.text.trim(),
      'rate_or_budget': _rateController.text.trim(),
      'about_me_interests': widget.interests,
      'skill_tags': widget.dataService.currentUser.skillTags,
      'id_type': widget.idType,
      'id_number': widget.idNumber,
      'id_front_url': '',
      'id_back_url': '',
      'portfolio_urls': _portfolioUrls.where((u) => u.isNotEmpty).toList(),
      'portfolio_captions': _portfolioCaptions,
    };

    try {
      if (widget.phone != null) {
        await widget.dataService.requestPhoneSignUpCode(
          phone: widget.phone!,
          profile: profile,
        );
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PhoneAuthScreen(
              dataService: widget.dataService,
              role: widget.role,
              phone: widget.phone,
              isSignUp: true,
              idFrontBytes: widget.idFrontBytes,
              idBackBytes: widget.idBackBytes,
            ),
          ),
        );
        return;
      }

      final authenticated = await widget.dataService.registerAccount(
        email: widget.email!,
        password: widget.password!,
        profile: profile,
      );
      if (!mounted) return;
      if (!authenticated) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Check your email to confirm your account, then sign in and upload your ID from your profile.',
            ),
          ),
        );
        Navigator.popUntil(context, (route) => route.isFirst);
        return;
      }
      try {
        final identity = await SupabaseService().uploadIdentityDocuments(
          frontBytes: widget.idFrontBytes,
          backBytes: widget.idBackBytes,
        );
        if (identity.isNotEmpty) {
          await widget.dataService.savePrivateIdentityDocuments(identity);
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Account created, but ID upload failed: $error'),
            ),
          );
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Welcome to CommissionHub, ${widget.fullName}! Your profile is saved.',
          ),
          backgroundColor: AppTheme.primaryBlue,
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => MainScreen(dataService: widget.dataService),
        ),
        (route) => false,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not create your account: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingProfile = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTalent = widget.role == UserRole.talent;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Create Profile (Step 2 of 2)',
          style: TextStyle(
            color: AppTheme.textDark,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Photo Upload / Placeholder (Connected to Supabase Storage)
                Center(
                  child: Column(
                    children: [
                      InkWell(
                        onTap: _handleUploadAvatar,
                        borderRadius: BorderRadius.circular(50),
                        child: Stack(
                          children: [
                            if (_avatarBytes != null)
                              CircleAvatar(
                                radius: 46,
                                backgroundImage: MemoryImage(_avatarBytes!),
                              )
                            else
                              PhotoPlaceholder.avatar(
                                radius: 46,
                                icon: _isUploadingAvatar
                                    ? Icons.sync
                                    : Icons.camera_alt_outlined,
                              ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: AppTheme.primaryBlue,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isUploadingAvatar
                            ? 'Uploading to Supabase...'
                            : (_avatarBytes != null
                                  ? 'Photo uploaded ✅'
                                  : 'Tap to upload Profile Picture'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const Text(
                        '(Saves to Supabase Storage: avatars bucket)',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 1. CHOOSE SCHOOL SECTION (ALL SCHOOL LEVELS)
                Row(
                  children: [
                    const Icon(
                      Icons.school,
                      size: 20,
                      color: AppTheme.primaryBlue,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Choose School Level *',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Select your current educational level from all available options:',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
                ),
                const SizedBox(height: 12),

                // Grid/Wrap of all School Levels
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _schoolLevels.map((lvl) {
                    final name = lvl['name'] as String;
                    final icon = lvl['icon'] as IconData;
                    final isSelected = _selectedSchoolLevel == name;

                    return InkWell(
                      onTap: () => setState(() => _selectedSchoolLevel = name),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.blueLight
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryBlue
                                : const Color(0xFFE2E8F0),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              icon,
                              size: 16,
                              color: isSelected
                                  ? AppTheme.primaryBlue
                                  : AppTheme.textMedium,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppTheme.primaryBlue
                                    : AppTheme.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // 2. REQUIRED TEXT FIELD TO MANUALLY INPUT SCHOOL OR UNIVERSITY NAME
                Row(
                  children: [
                    const Icon(
                      Icons.account_balance,
                      size: 20,
                      color: AppTheme.primaryBlue,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'School or University Name *',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Required text field: Manually enter your specific campus or institution name.',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _schoolNameController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.business_outlined, size: 20),
                    hintText: 'e.g., Batangas State University, DLSU, UST...',
                    helperText: 'Required: Campus affiliation verified for escrow security',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'School or University name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // 3. WORKING / EMPLOYMENT STATUS OPTION
                Row(
                  children: [
                    const Icon(
                      Icons.work,
                      size: 20,
                      color: AppTheme.primaryBlue,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Employment / Working Status *',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Specify your current work or student status:',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
                ),
                const SizedBox(height: 12),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _employmentStatuses.map((status) {
                    final name = status['name'] as String;
                    final icon = status['icon'] as IconData;
                    final isSelected = _selectedEmploymentStatus == name;

                    return ChoiceChip(
                      avatar: Icon(
                        icon,
                        size: 15,
                        color: isSelected ? Colors.white : AppTheme.textMedium,
                      ),
                      label: Text(name),
                      selected: isSelected,
                      onSelected: (_) =>
                          setState(() => _selectedEmploymentStatus = name),
                      selectedColor: AppTheme.primaryBlue,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isSelected ? Colors.white : AppTheme.textDark,
                      ),
                      backgroundColor: const Color(0xFFF8FAFC),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Professional Headline & Bio
                const Text(
                  'Professional Title & Bio',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: isTalent
                        ? 'Talent Title / Primary Skill'
                        : 'Client Organization / Title',
                    prefixIcon: const Icon(Icons.badge_outlined, size: 20),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _bioController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Bio & Introduction',
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Portfolio Photos (Tap to upload to Supabase Storage: portfolio bucket)
                if (isTalent) ...[
                  const Text(
                    'Portfolio Work (Supabase Storage)',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tap any box to upload samples to your portfolio storage bucket.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textLight),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(3, (i) {
                      final hasBytes = _portfolioBytesList[i] != null;
                      final hasUrl = _portfolioUrls[i].isNotEmpty;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: (hasBytes || hasUrl)
                            ? GestureDetector(
                                onTap: () => ImageViewerDialog.show(
                                  context,
                                  imageBytes: _portfolioBytesList[i],
                                  imageUrl: hasUrl ? _portfolioUrls[i] : null,
                                  title: 'Work Sample #${i + 1}',
                                  caption: _portfolioCaptions[i],
                                  onChangePhoto: () {
                                    Navigator.pop(context);
                                    _handleUploadPortfolio(i);
                                  },
                                  onDelete: () {
                                    Navigator.pop(context);
                                    setState(() {
                                      _portfolioBytesList[i] = null;
                                      _portfolioUrls[i] = '';
                                      _portfolioCaptions[i] = '';
                                    });
                                  },
                                ),
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: hasBytes
                                          ? Image.memory(
                                              _portfolioBytesList[i]!,
                                              width: 90,
                                              height: 90,
                                              fit: BoxFit.cover,
                                            )
                                          : Image.network(
                                              _portfolioUrls[i],
                                              width: 90,
                                              height: 90,
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                    Positioned(
                                      bottom: 4,
                                      right: 4,
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.6),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.zoom_in,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : PhotoPlaceholder.portfolio(
                                label: 'Upload ${i + 1}',
                                onTap: () => _handleUploadPortfolio(i),
                              ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                ],

                // Complete Profile Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    onPressed: _isSavingProfile ? null : _finishProfile,
                    child: _isSavingProfile
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Create Account & Save Profile',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
