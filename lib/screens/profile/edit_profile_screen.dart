import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../services/app_data_service.dart';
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

  void _saveProfile() {
    final user = widget.dataService.currentUser;
    widget.dataService.currentUser = user.copyWith(
      name: _nameController.text.trim(),
      title: _titleController.text.trim(),
      bio: _bioController.text.trim(),
      schoolName: _schoolNameController.text.trim(),
      schoolLevel: _selectedSchoolLevel,
      employmentStatus: _selectedEmploymentStatus,
      rateOrBudget: _rateController.text.trim(),
      aboutMeInterests: _interests,
    );
    widget.dataService.notifyListeners();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully!'),
        backgroundColor: AppTheme.primaryBlue,
      ),
    );
    Navigator.pop(context);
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
            // Avatar Placeholder Section
            Center(
              child: Column(
                children: [
                  PhotoPlaceholder.avatar(
                    radius: 46,
                    icon: Icons.person_outline,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Photo placeholder blank (Database will be connected later).'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Photo Placeholder (Database hookup later)',
                    style: TextStyle(fontSize: 11, color: AppTheme.textLight),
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
            const Text('Rate or Budget (e.g., \$25/hr or \$300/proj)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textDark)),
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
            const SizedBox(height: 24),

            // Portfolio Photos (Blank Placeholders)
            const Text('Portfolio Photos (Placeholders)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textDark)),
            const SizedBox(height: 4),
            const Text('All photo slots left blank until database connection.', style: TextStyle(fontSize: 11, color: AppTheme.textLight)),
            const SizedBox(height: 10),
            Row(
              children: [
                PhotoPlaceholder.portfolio(label: 'Work 1'),
                const SizedBox(width: 8),
                PhotoPlaceholder.portfolio(label: 'Work 2'),
                const SizedBox(width: 8),
                PhotoPlaceholder.portfolio(label: 'Work 3'),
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
                  'Save Profile Details',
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
