import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../services/app_data_service.dart';
import '../../widgets/photo_placeholder.dart';
import '../main_screen.dart';

class CreateProfileScreen extends StatefulWidget {
  final AppDataService dataService;
  final String fullName;
  final int age;
  final String birthday;
  final String idType;
  final String idNumber;
  final UserRole role;
  final List<String> interests;

  const CreateProfileScreen({
    super.key,
    required this.dataService,
    required this.fullName,
    required this.age,
    required this.birthday,
    required this.idType,
    required this.idNumber,
    required this.role,
    required this.interests,
  });

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // Required School / University name
  final _schoolNameController = TextEditingController(text: 'Batangas State University');
  final _titleController = TextEditingController(text: 'Flutter & UI/UX Developer');
  final _bioController = TextEditingController(
    text: 'Student at Batangas State University. Passionate about software development, UI design, and verified campus commissions.',
  );
  final _rateController = TextEditingController(text: '\$25/hr');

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
    {'name': 'Self-Employed / Freelancer', 'icon': Icons.laptop_chromebook_outlined},
    {'name': 'Seeking Opportunities', 'icon': Icons.person_search_outlined},
  ];

  late String _selectedEmploymentStatus;

  @override
  void initState() {
    super.initState();
    _selectedSchoolLevel = _schoolLevels[0]['name'];
    _selectedEmploymentStatus = _employmentStatuses[1]['name']; // Working Student
  }

  @override
  void dispose() {
    _schoolNameController.dispose();
    _titleController.dispose();
    _bioController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  void _finishProfile() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    // Save sign up and profile information
    widget.dataService.signUp(
      fullName: widget.fullName,
      age: widget.age,
      birthday: widget.birthday,
      idType: widget.idType,
      idNumber: widget.idNumber,
      interests: widget.interests,
      role: widget.role,
    );

    widget.dataService.completeProfile(
      schoolLevel: _selectedSchoolLevel,
      schoolName: _schoolNameController.text.trim(),
      employmentStatus: _selectedEmploymentStatus,
      title: _titleController.text.trim(),
      bio: _bioController.text.trim(),
      rateOrBudget: _rateController.text.trim(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Welcome to CommissionHub, ${widget.fullName}!'),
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
                // Profile Photo Blank Placeholder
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
                      const SizedBox(height: 8),
                      const Text(
                        'Profile Photo Placeholder',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const Text(
                        '(Left blank - DB connected later)',
                        style: TextStyle(fontSize: 11, color: AppTheme.textLight),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 1. CHOOSE SCHOOL SECTION (ALL SCHOOL LEVELS)
                Row(
                  children: [
                    const Icon(Icons.school, size: 20, color: AppTheme.primaryBlue),
                    const SizedBox(width: 8),
                    const Text(
                      'Choose School Level *',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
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
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.blueLight : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppTheme.primaryBlue : const Color(0xFFE2E8F0),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              icon,
                              size: 16,
                              color: isSelected ? AppTheme.primaryBlue : AppTheme.textMedium,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? AppTheme.primaryBlue : AppTheme.textDark,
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
                    const Icon(Icons.account_balance, size: 20, color: AppTheme.primaryBlue),
                    const SizedBox(width: 8),
                    const Text(
                      'School or University Name *',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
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
                    const Icon(Icons.work, size: 20, color: AppTheme.primaryBlue),
                    const SizedBox(width: 8),
                    const Text(
                      'Employment / Working Status *',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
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
                      onSelected: (_) => setState(() => _selectedEmploymentStatus = name),
                      selectedColor: AppTheme.primaryBlue,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : AppTheme.textDark,
                      ),
                      backgroundColor: const Color(0xFFF8FAFC),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected ? AppTheme.primaryBlue : const Color(0xFFE2E8F0),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Professional Headline & Bio
                const Text(
                  'Professional Title & Bio',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: isTalent ? 'Talent Title / Primary Skill' : 'Client Organization / Title',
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

                // Portfolio Photos (Blank Placeholders for DB later)
                if (isTalent) ...[
                  const Text(
                    'Portfolio Work (Blank Placeholders)',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Photo slots left blank until the database is connected.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textLight),
                  ),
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
                    onPressed: _finishProfile,
                    child: const Text(
                      'Complete Profile & Enter CommissionHub',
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
