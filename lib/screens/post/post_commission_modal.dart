import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/commission_item.dart';
import '../../services/app_data_service.dart';

class PostCommissionModal extends StatefulWidget {
  final AppDataService dataService;

  const PostCommissionModal({
    super.key,
    required this.dataService,
  });

  @override
  State<PostCommissionModal> createState() => _PostCommissionModalState();
}

class _PostCommissionModalState extends State<PostCommissionModal> {
  int _currentStep = 0;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedCategory = 'Coding';
  String _locationType = 'Remote';
  DateTime _selectedDeadline = DateTime.now().add(const Duration(days: 7));

  final List<String> _categories = [
    'Coding',
    'Design',
    'Tutoring',
    'Writing',
    'Translation',
    'Tech Help',
  ];

  void _submitCommission() {
    final title = _titleController.text.trim();
    final budget = double.tryParse(_budgetController.text.trim()) ?? 100.0;
    final description = _descriptionController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a commission title')),
      );
      return;
    }

    final newCommission = CommissionItem(
      id: 'comm_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description.isEmpty ? 'Task posted on CommissionHub with verified escrow protection.' : description,
      category: _selectedCategory,
      budget: budget,
      budgetType: 'Fixed Escrow',
      clientName: widget.dataService.currentUser.name,
      clientAvatar: '',
      isPhotoVerified: true,
      isCampusVerified: true,
      campusName: widget.dataService.currentUser.campus,
      skillTags: ['#${_selectedCategory.toUpperCase()}', '#VERIFIED'],
      deadline: 'Due: ${_selectedDeadline.month}/${_selectedDeadline.day}/${_selectedDeadline.year}',
      currentBids: 0,
      coverImageUrl: '',
      location: _locationType,
      isEscrowGuaranteed: true,
    );

    widget.dataService.addCommission(newCommission);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🎉 Commission posted! \$${budget.toStringAsFixed(2)} locked in Escrow Vault.'),
        backgroundColor: AppTheme.primaryBlue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Post Commission (Step ${_currentStep + 1}/4)',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(),

          // Step Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: _buildCurrentStepContent(),
            ),
          ),

          // Bottom Step Controls
          Row(
            children: [
              if (_currentStep > 0)
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => setState(() => _currentStep--),
                    child: const Text('Back'),
                  ),
                ),
              if (_currentStep > 0) const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    if (_currentStep < 3) {
                      setState(() => _currentStep++);
                    } else {
                      _submitCommission();
                    }
                  },
                  child: Text(
                    _currentStep == 3 ? 'Fund Escrow & Post' : 'Next Step',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case 0:
        // Step 1: Upload reference photos
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Step 1: Upload Reference Photos or Sketches',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Help talents understand your vision with mockups, documents, or sketches.',
              style: TextStyle(color: AppTheme.textMedium, fontSize: 13),
            ),
            const SizedBox(height: 18),
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, size: 48, color: AppTheme.primaryBlue),
                  SizedBox(height: 10),
                  Text(
                    'Tap to upload reference image',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textDark),
                  ),
                  SizedBox(height: 4),
                  Text('PNG, JPG, PDF up to 25MB', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          ],
        );

      case 1:
        // Step 2: Title and set budget
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Step 2: Task Title & Escrow Vault Budget',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your budget is safely locked in the Escrow Vault until you approve the deliverable.',
              style: TextStyle(color: AppTheme.textMedium, fontSize: 13),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Commission Title',
                hintText: 'e.g. Flutter Mobile App Feed UI',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _budgetController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Escrow Budget (\$ USD)',
                hintText: '120.00',
                prefixIcon: const Icon(Icons.attach_money),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        );

      case 2:
        // Step 3: Choose category
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Step 3: Select Skill Category',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _categories.map((category) {
                final isSelected = _selectedCategory == category;
                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryBlue,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textDark,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (val) {
                    setState(() => _selectedCategory = category);
                  },
                );
              }).toList(),
            ),
          ],
        );

      case 3:
      default:
        // Step 4: Describe task, deadline via calendar & location
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Step 4: Task Scope, Calendar Deadline & Location',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Task Description & Deliverables',
                hintText: 'Describe requirements, milestones, and expected outputs...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_month, color: AppTheme.primaryBlue),
              title: const Text('Deadline / Session Date', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${_selectedDeadline.month}/${_selectedDeadline.day}/${_selectedDeadline.year}'),
              trailing: TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDeadline,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setState(() => _selectedDeadline = picked);
                  }
                },
                child: const Text('Pick Date'),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Remote', style: TextStyle(fontSize: 13)),
                    value: 'Remote',
                    groupValue: _locationType,
                    onChanged: (val) => setState(() => _locationType = val!),
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Local (Campus)', style: TextStyle(fontSize: 13)),
                    value: 'Local • Santo Tomas',
                    groupValue: _locationType,
                    onChanged: (val) => setState(() => _locationType = val!),
                  ),
                ),
              ],
            ),
          ],
        );
    }
  }
}
