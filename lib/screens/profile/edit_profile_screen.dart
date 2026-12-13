import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../../theme/app_theme.dart';
import '../../services/app_data_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/photo_placeholder.dart';

class EditProfileScreen extends StatefulWidget {
  final AppDataService dataService;

  const EditProfileScreen({
    super.key,
    required this.dataService,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _titleController;
  late TextEditingController _bioController;
  late TextEditingController _schoolNameController;
  late TextEditingController _rateController;
  late String _selectedSchoolLevel;
  late String _selectedEmploymentStatus;
  late List<String> _interests;

  // Supabase Avatar Upload
  Uint8List? _avatarBytes;
  String _uploadedAvatarUrl = '';
  bool _isUploadingAvatar = false;

  final List<String> _schoolLevels = [
    'College / University',
    'Senior High School',
    'Junior High School',
    'Elementary',
    'Vocational / Technical',
    'Graduate / Post-Graduate',
  ];

  final List<String> _employmentStatuses = [
    'Student',
    'Working Student',
    'Employed Full-Time',
    'Employed Part-Time',
    'Self-Employed / Freelancer',
    'Seeking Opportunities',
  ];

  final _customInterestController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = widget.dataService.currentUser;
    _nameController = TextEditingController(text: user.name);
    _titleController = TextEditingController(text: user.title);
    _bioController = TextEditingController(text: user.bio);
    _schoolNameController = TextEditingController(text: user.schoolName);
    _rateController = TextEditingController(text: user.rateOrBudget);
    _selectedSchoolLevel = user.schoolLevel.isNotEmpty ? user.schoolLevel : _schoolLevels[0];
    _selectedEmploymentStatus = user.employmentStatus.isNotEmpty ? user.employmentStatus : _employmentStatuses[1];
    _interests = List.from(user.aboutMeInterests);
    _uploadedAvatarUrl = user.avatarUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _bioController.dispose();
    _schoolNameController.dispose();
    _rateController.dispose();
    _customInterestController.dispose();
    super.dispose();
  }

  Future<void> _handleUploadAvatar() async {
    final bytes = await SupabaseService().pickImage();
    if (bytes == null || !mounted) return;
    setState(() {
      _avatarBytes = bytes;
      _isUploadingAvatar = true;
    });
    try {
      final filename = 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final url = await SupabaseService().uploadImage(
        bucketName: 'avatars',
        filePath: SupabaseService().userImagePath(filename),
        bytes: bytes,
      );

      if (!mounted) return;
      setState(() {
        _isUploadingAvatar = false;
        _uploadedAvatarUrl = url;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photo uploaded. Save your profile to keep it.'),
          backgroundColor: AppTheme.primaryBlue,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isUploadingAvatar = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profile photo could not be uploaded: $error'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  void _addInterest() {
    final text = _customInterestController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      final item = text.startsWith('✨ ') ? text : '✨ $text';
      if (!_interests.contains(item)) {
        _interests.add(item);
      }
      _customInterestController.clear();
    });
  }

  Future<void> _saveProfile() async {
    final user = widget.dataService.currentUser;
    final updatedUser = user.copyWith(
      name: _nameController.text.trim(),
      title: _titleController.text.trim(),
      bio: _bioController.text.trim(),
      schoolName: _schoolNameController.text.trim(),
      schoolLevel: _selectedSchoolLevel,
      employmentStatus: _selectedEmploymentStatus,
      rateOrBudget: _rateController.text.trim(),
      aboutMeInterests: _interests,
      avatarUrl: _uploadedAvatarUrl.isNotEmpty ? _uploadedAvatarUrl : user.avatarUrl,
    );

    try {
      await SupabaseService().saveProfile({
        'full_name': updatedUser.name,
        'school_name': updatedUser.schoolName,
        'school_level': updatedUser.schoolLevel,
        'employment_status': updatedUser.employmentStatus,
        'title': updatedUser.title,
        'bio': updatedUser.bio,
        'rate_or_budget': updatedUser.rateOrBudget,
        'about_me_interests': updatedUser.aboutMeInterests,
        'avatar_url': updatedUser.avatarUrl,
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Profile could not be saved: $error'), backgroundColor: Colors.red.shade700),
        );
      }
      return;
    }

    widget.dataService.currentUser = updatedUser;
    widget.dataService.notifyDataChanged();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated and synced with Supabase!'),
          backgroundColor: AppTheme.primaryBlue,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppTheme.textDark, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: AppTheme.primaryBlue, size: 26),
            onPressed: _saveProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar Placeholder / Upload Section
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
                        else if (_uploadedAvatarUrl.isNotEmpty)
                          CircleAvatar(
                            radius: 46,
                            backgroundImage: NetworkImage(_uploadedAvatarUrl),
                          )
                        else
                          PhotoPlaceholder.avatar(
                            radius: 46,
                            icon: _isUploadingAvatar ? Icons.sync : Icons.camera_alt_outlined,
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
                  const SizedBox(height: 6),
                  Text(
                    _isUploadingAvatar
                        ? 'Uploading to Supabase...'
                        : 'Tap avatar to upload photo to Supabase',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryBlue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Full Name
            const Text('Full Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textDark)),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              ),
            ),
            const SizedBox(height: 16),

            // Title / Headline
            const Text('Headline / Title', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textDark)),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              ),
            ),
            const SizedBox(height: 16),

            // Bio
            const Text('About Me / Bio', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textDark)),
            const SizedBox(height: 6),
            TextField(
              controller: _bioController,
              maxLines: 3,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              ),
            ),
            const SizedBox(height: 20),

            // Required School / University Name
            const Text('School or University Name * (Required)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textDark)),
            const SizedBox(height: 6),
            TextField(
              controller: _schoolNameController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.school, size: 20, color: AppTheme.primaryBlue),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              ),
            ),
            const SizedBox(height: 20),

            // School Level
            const Text('School Level', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textDark)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedSchoolLevel,
                  isExpanded: true,
                  items: _schoolLevels.map((lvl) {
                    return DropdownMenuItem(value: lvl, child: Text(lvl));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedSchoolLevel = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Employment Status
            const Text('Employment / Working Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textDark)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedEmploymentStatus,
                  isExpanded: true,
                  items: _employmentStatuses.map((st) {
                    return DropdownMenuItem(value: st, child: Text(st));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedEmploymentStatus = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Rate or Budget
            const Text('Rate or Budget (e.g., ₱350/hr or ₱1,500/proj)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textDark)),
            const SizedBox(height: 6),
            TextField(
              controller: _rateController,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              ),
            ),
            const SizedBox(height: 20),

            // About Me Interests
            const Text('About Me Interests & Skills', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textDark)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _interests.map((interest) {
                return Chip(
                  label: Text(interest),
                  onDeleted: () {
                    setState(() => _interests.remove(interest));
                  },
                  deleteIconColor: Colors.grey.shade600,
                  backgroundColor: const Color(0xFFF1F5F9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customInterestController,
                    decoration: const InputDecoration(
                      hintText: 'Add custom interest...',
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _addInterest(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _addInterest,
                  child: const Text('Add', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                onPressed: _saveProfile,
                child: const Text(
                  'Save Profile & Sync with Supabase',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
