import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../services/app_data_service.dart';
import '../../widgets/photo_placeholder.dart';
import '../../services/supabase_service.dart';
import 'create_profile_screen.dart';

class SignUpScreen extends StatefulWidget {
  final AppDataService dataService;

  const SignUpScreen({super.key, required this.dataService});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  // Full Name, Age, Birthday controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _ageController = TextEditingController();
  final _birthdayController = TextEditingController();
  DateTime? _selectedBirthday;

  // ID Verification
  String _selectedIdType = 'Student ID';
  final _idNumberController = TextEditingController();
  bool _hasFrontIdImage = false;
  bool _hasBackIdImage = false;
  Uint8List? _frontIdBytes;
  Uint8List? _backIdBytes;

  Future<void> _handleUploadFrontId() async {
    final bytes = await SupabaseService().pickImage();
    if (bytes != null) {
      setState(() {
        _hasFrontIdImage = true;
        _frontIdBytes = bytes;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Front ID selected. It will upload securely after sign-up.',
            ),
            backgroundColor: AppTheme.primaryBlue,
          ),
        );
      }
    }
  }

  Future<void> _handleUploadBackId() async {
    final bytes = await SupabaseService().pickImage();
    if (bytes != null) {
      setState(() {
        _hasBackIdImage = true;
        _backIdBytes = bytes;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Back ID selected. It will upload securely after sign-up.',
            ),
            backgroundColor: AppTheme.primaryBlue,
          ),
        );
      }
    }
  }

  final List<String> _idTypes = [
    'Student ID',
    'National ID (PhilSys)',
    'Driver\'s License',
    'Passport',
    'UMID / SSS',
    'Postal ID',
    'PRC License',
  ];

  // Role separation (Talent vs Client)
  UserRole _selectedRole = UserRole.talent;
  bool _useSmsSignUp = false;

  // About Me Section - Interests list
  final List<String> _availableInterests = [
    '💻 Flutter & Mobile Dev',
    '🎨 UI/UX & Figma',
    '🌐 Web Development',
    '🖌️ Graphic Design & Logo',
    '📚 Academic Tutoring',
    '✍️ Content & Copywriting',
    '🎬 Video Editing & Motion',
    '🎵 Music & Audio Production',
    '📸 Photography & Photo Editing',
    '🤖 AI Prompt Engineering',
    '🔬 Research & Proofreading',
    '🎮 Game Development',
    '📐 Math & Science Solving',
    '💼 Virtual Assistance & Admin',
  ];

  final Set<String> _selectedInterests = {
    '💻 Flutter & Mobile Dev',
    '🎨 UI/UX & Figma',
  };

  // Manual interest input
  final _customInterestController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _ageController.dispose();
    _birthdayController.dispose();
    _idNumberController.dispose();
    _customInterestController.dispose();
    super.dispose();
  }

  void _pickBirthday() async {
    final now = DateTime.now();
    final initial = _selectedBirthday ?? DateTime(now.year - 20, 5, 18);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1960),
      lastDate: DateTime(now.year - 14, now.month, now.day),
    );

    if (picked != null) {
      setState(() {
        _selectedBirthday = picked;
        _birthdayController.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';

        // Auto compute age
        int age = now.year - picked.year;
        if (now.month < picked.month ||
            (now.month == picked.month && now.day < picked.day)) {
          age--;
        }
        _ageController.text = age.toString();
      });
    }
  }

  void _addCustomInterest() {
    final text = _customInterestController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      final formatted = text.startsWith('✨ ') ? text : '✨ $text';
      if (!_availableInterests.contains(formatted)) {
        _availableInterests.add(formatted);
      }
      _selectedInterests.add(formatted);
      _customInterestController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added "$text" to your interests!'),
        duration: const Duration(seconds: 2),
        backgroundColor: AppTheme.primaryBlue,
      ),
    );
  }

  void _proceedToCreateProfile() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_selectedInterests.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select or add at least one interest in About Me.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final age = int.tryParse(_ageController.text.trim()) ?? 20;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateProfileScreen(
          dataService: widget.dataService,
          email: _useSmsSignUp ? null : _emailController.text.trim(),
          phone: _useSmsSignUp
              ? _phoneController.text.replaceAll(RegExp(r'[\s()-]'), '')
              : null,
          password: _useSmsSignUp ? null : _passwordController.text,
          fullName: _nameController.text.trim(),
          age: age,
          birthday: _birthdayController.text.trim(),
          idType: _selectedIdType,
          idNumber: _idNumberController.text.trim(),
          role: _selectedRole,
          interests: _selectedInterests.toList(),
          idFrontBytes: _frontIdBytes,
          idBackBytes: _backIdBytes,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'Sign Up (Step 1 of 2)',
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
                // Mode Separation Banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.blueLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.blueBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select Your Primary Mode',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Separate modes ensure you only see features relevant to what you want to do:',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMedium,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: const Text(
                                '🎓 Talent Mode\n(Do Tasks & Earn)',
                              ),
                              selected: _selectedRole == UserRole.talent,
                              onSelected: (_) => setState(
                                () => _selectedRole = UserRole.talent,
                              ),
                              selectedColor: AppTheme.primaryBlue,
                              labelStyle: TextStyle(
                                color: _selectedRole == UserRole.talent
                                    ? Colors.white
                                    : AppTheme.textDark,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ChoiceChip(
                              label: const Text(
                                '💼 Client Mode\n(Hire & Post Gigs)',
                              ),
                              selected: _selectedRole == UserRole.client,
                              onSelected: (_) => setState(
                                () => _selectedRole = UserRole.client,
                              ),
                              selectedColor: AppTheme.primaryBlue,
                              labelStyle: TextStyle(
                                color: _selectedRole == UserRole.client
                                    ? Colors.white
                                    : AppTheme.textDark,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // SECTION 1: PERSONAL INFORMATION
                const Text(
                  '1. Personal Information',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Full Name, Age, and Birthday are required for campus trust and escrow safety.',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
                ),
                const SizedBox(height: 14),

                // Full Name
                const Text(
                  'Full Name *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.person_outline, size: 20),
                    hintText: 'e.g., Maria Santos',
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
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Full Name is required'
                      : null,
                ),
                const SizedBox(height: 14),

                const Text(
                  'Choose how you want to create your account',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('Email'),
                      icon: Icon(Icons.email_outlined),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('SMS'),
                      icon: Icon(Icons.sms_outlined),
                    ),
                  ],
                  selected: {_useSmsSignUp},
                  onSelectionChanged: (selection) => setState(() {
                    _useSmsSignUp = selection.first;
                    if (_useSmsSignUp) _passwordController.clear();
                  }),
                ),
                const SizedBox(height: 14),
                if (_useSmsSignUp)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      'We’ll text a one-time verification code. No password is needed for SMS sign-up.',
                      style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
                    ),
                  ),
                Text(
                  _useSmsSignUp ? 'Mobile number *' : 'Email address *',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _useSmsSignUp
                      ? _phoneController
                      : _emailController,
                  keyboardType: _useSmsSignUp
                      ? TextInputType.phone
                      : TextInputType.emailAddress,
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      _useSmsSignUp
                          ? Icons.phone_android_outlined
                          : Icons.email_outlined,
                      size: 20,
                    ),
                    hintText: _useSmsSignUp
                        ? '+639171234567'
                        : 'you@campus.edu.ph',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (_useSmsSignUp) {
                      final phone = (value ?? '').replaceAll(
                        RegExp(r'[\s()-]'),
                        '',
                      );
                      return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone)
                          ? null
                          : 'Use a valid international format, e.g. +639171234567';
                    }
                    final email = value?.trim() ?? '';
                    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                        ? null
                        : 'Enter a valid email address';
                  },
                ),
                if (!_useSmsSignUp) ...[
                  const SizedBox(height: 14),
                  const Text(
                    'Password *',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline, size: 20),
                      hintText: 'At least 8 characters',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) => (value?.length ?? 0) >= 8
                        ? null
                        : 'Use at least 8 characters',
                  ),
                  const SizedBox(height: 14),
                ],

                // Birthday & Age Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Birthday
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Birthday *',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _birthdayController,
                            readOnly: true,
                            onTap: _pickBirthday,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 18,
                              ),
                              hintText: 'YYYY-MM-DD',
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Age
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Age *',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _ageController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(
                                Icons.cake_outlined,
                                size: 18,
                              ),
                              hintText: 'Age',
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty)
                                return 'Required';
                              final n = int.tryParse(v);
                              if (n == null || n < 15 || n > 100)
                                return 'Invalid';
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // SECTION 2: ID VERIFICATION
                const Text(
                  '2. ID Verification',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Upload photos to verify your student or national identity. Placeholders remain blank until database connection.',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
                ),
                const SizedBox(height: 14),

                // ID Type Dropdown
                const Text(
                  'ID Type *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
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
                      value: _selectedIdType,
                      isExpanded: true,
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: AppTheme.textDark,
                      ),
                      items: _idTypes.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(
                            type,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.textDark,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedIdType = val);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // ID Number
                const Text(
                  'ID Number *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _idNumberController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.badge_outlined, size: 20),
                    hintText: 'e.g., 2024-00123-SR-0',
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
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'ID Number is required'
                      : null,
                ),
                const SizedBox(height: 14),

                // Blank Photo Placeholders for ID Upload (Connected to Supabase Storage)
                Row(
                  children: [
                    Expanded(
                      child: PhotoPlaceholder.idUpload(
                        label: 'Front of ID',
                        subtitle: _hasFrontIdImage
                            ? 'Selected securely ✅'
                            : 'Tap to select photo',
                        isUploaded: _hasFrontIdImage,
                        onTap: _handleUploadFrontId,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PhotoPlaceholder.idUpload(
                        label: 'Back / Selfie',
                        subtitle: _hasBackIdImage
                            ? 'Selected securely ✅'
                            : 'Tap to select photo',
                        isUploaded: _hasBackIdImage,
                        onTap: _handleUploadBackId,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'ℹ️ Note: Photo placeholders are left blank for now until the backend database is connected.',
                  style: TextStyle(
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                    color: AppTheme.textLight,
                  ),
                ),
                const SizedBox(height: 28),

                // SECTION 3: ABOUT ME (INTERESTS + MANUAL INPUT)
                const Text(
                  '3. About Me & Interests',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Choose from the variety of interests below or add your own custom interest manually.',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
                ),
                const SizedBox(height: 14),

                // Interests Chips Selection
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableInterests.map((interest) {
                    final isSelected = _selectedInterests.contains(interest);
                    return FilterChip(
                      label: Text(interest),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedInterests.add(interest);
                          } else {
                            _selectedInterests.remove(interest);
                          }
                        });
                      },
                      selectedColor: AppTheme.blueLight,
                      checkmarkColor: AppTheme.primaryBlue,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isSelected
                            ? AppTheme.primaryBlue
                            : AppTheme.textDark,
                      ),
                      backgroundColor: const Color(0xFFF1F5F9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : Colors.transparent,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Manual Input Option to add custom interest
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Don\'t see your interest? Add your own:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _customInterestController,
                              decoration: const InputDecoration(
                                hintText: 'e.g., Drone Videography, AutoCAD, French...',
                                hintStyle: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textLight,
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                  borderSide: BorderSide(
                                    color: Color(0xFFCBD5E1),
                                  ),
                                ),
                                isDense: true,
                              ),
                              onSubmitted: (_) => _addCustomInterest(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryBlue,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _addCustomInterest,
                            icon: const Icon(
                              Icons.add,
                              size: 16,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Add',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Next Button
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
                    onPressed: _proceedToCreateProfile,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Next: Create Profile',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
