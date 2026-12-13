import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../../theme/app_theme.dart';
import '../../models/commission_item.dart';
import '../../services/app_data_service.dart';
import '../../services/supabase_service.dart';

/// Single scrollable modal for posting commission tasks.
/// Eliminates multi-step friction and supports custom skill categories and Pesos (₱).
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
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController(text: '1500');
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _customCategoryController = TextEditingController();

  String _selectedCategory = 'Coding';
  String _locationType = 'Remote (Online)';
  DateTime _selectedDeadline = DateTime.now().add(const Duration(days: 7));

  // Optional Reference Photo
  Uint8List? _referenceImageBytes;
  String _referenceImageUrl = '';
  bool _isUploadingImage = false;
  bool _isSubmitting = false;

  final List<String> _commonCategories = [
    'Coding',
    'Design',
    'Tutoring',
    'Writing',
    'Translation',
    'Tech Help',
    'Custom / Other',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _budgetController.dispose();
    _descriptionController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  Future<void> _pickReferenceImage() async {
    final bytes = await SupabaseService().pickImage();
    if (bytes == null || !mounted) return;

    setState(() {
      _referenceImageBytes = bytes;
      _isUploadingImage = true;
    });

    try {
      final storage = SupabaseService();
      final filename = 'commission_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final url = await storage.uploadImage(
        bucketName: 'commissions',
        filePath: storage.userImagePath(filename),
        bytes: bytes,
      );
      if (!mounted) return;
      setState(() {
        _isUploadingImage = false;
        _referenceImageUrl = url;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reference image saved.'),
          backgroundColor: AppTheme.primaryBlue,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isUploadingImage = false;
        _referenceImageBytes = null;
        _referenceImageUrl = '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Reference image could not be uploaded: $error'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _submitCommission() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isSubmitting) return;

    final title = _titleController.text.trim();
    final budget = double.tryParse(_budgetController.text.trim().replaceAll(',', '')) ?? 1000.0;
    final description = _descriptionController.text.trim();

    // Determine final category (use custom text if provided or selected)
    String finalCategory = _selectedCategory;
    final customText = _customCategoryController.text.trim();
    if (customText.isNotEmpty) {
      finalCategory = customText;
    } else if (_selectedCategory == 'Custom / Other') {
      finalCategory = 'General Commission';
    }

    final currentUser = widget.dataService.currentUser;

    final newCommission = CommissionItem(
      id: 'comm_${DateTime.now().millisecondsSinceEpoch}',
      clientId: widget.dataService.currentUser.id,
      title: title,
      description: description.isEmpty
          ? 'Campus commission task posted on CommissionHub with direct mutual agreement.'
          : description,
      category: finalCategory,
      budget: budget,
      budgetType: 'Fixed Rate (₱)',
      clientName: currentUser.name,
      clientAvatar: currentUser.avatarUrl,
      isPhotoVerified: true,
      isCampusVerified: true,
      campusName: currentUser.campus,
      skillTags: [
        '#${finalCategory.replaceAll(' ', '').toUpperCase()}',
        '#${currentUser.campus.replaceAll(' ', '')}',
        '#VERIFIED',
      ],
      deadline: 'Due: ${_selectedDeadline.month}/${_selectedDeadline.day}/${_selectedDeadline.year}',
      currentBids: 0,
      coverImageUrl: _referenceImageUrl,
      location: _locationType,
      isEscrowGuaranteed: true,
    );

    setState(() => _isSubmitting = true);
    try {
      await widget.dataService.addCommission(newCommission, deadline: _selectedDeadline);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Commission posted under "$finalCategory" for ₱${budget.toStringAsFixed(0)}.'),
          backgroundColor: AppTheme.primaryBlue,
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not post this commission: $error'), backgroundColor: Colors.red.shade700),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Post Commission Task',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Text(
                      'Single scrollable form • Direct mutual agreement',
                      style: TextStyle(fontSize: 11.5, color: AppTheme.textMedium),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppTheme.textMedium),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Single Scrollable Form Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Commission Title
                    const Text(
                      'Commission Title *',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        hintText: 'e.g. Flutter Mobile App Feed UI, Calculus 3 Tutoring',
                        prefixIcon: const Icon(Icons.title, size: 20, color: AppTheme.primaryBlue),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter a task title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),

                    // 2. Skill Category & Custom Category Input
                    const Text(
                      'Skill Category *',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pick from common categories or type your own custom skill below:',
                      style: TextStyle(fontSize: 11.5, color: AppTheme.textMedium),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _commonCategories.map((category) {
                        final isSelected = _selectedCategory == category;
                        return ChoiceChip(
                          label: Text(category),
                          selected: isSelected,
                          selectedColor: AppTheme.primaryBlue,
                          backgroundColor: const Color(0xFFF1F5F9),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppTheme.textDark,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            fontSize: 12,
                          ),
                          onSelected: (val) {
                            setState(() => _selectedCategory = category);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),

                    // Manual Custom Skill Category Field
                    TextFormField(
                      controller: _customCategoryController,
                      decoration: InputDecoration(
                        labelText: 'Or Type Custom Skill Category (Optional)',
                        hintText: 'e.g. Video Subtitling, 3D Blender, Proofreading',
                        prefixIcon: const Icon(Icons.edit_note, size: 20, color: AppTheme.primaryBlue),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 3. Budget (₱ Philippine Pesos)
                    const Text(
                      'Budget (₱ PHP - Pesos) *',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _budgetController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        prefixIcon: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Text(
                            '₱',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                        ),
                        hintText: 'e.g. 1500',
                        helperText: 'Direct peer-to-peer agreement in Philippine Pesos (₱)',
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter a budget in Pesos';
                        }
                        if (double.tryParse(val.replaceAll(',', '')) == null) {
                          return 'Please enter a valid amount';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),

                    // 4. Description & Scope
                    const Text(
                      'Task Scope & Requirements *',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Describe deliverables, instructions, tools required, and any project notes...',
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please provide task description';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),

                    // 5. Deadline & Delivery Date
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.blueLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.calendar_month, color: AppTheme.primaryBlue, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Expected Delivery Date', style: TextStyle(fontSize: 11, color: AppTheme.textMedium)),
                                  Text(
                                    '${_selectedDeadline.month}/${_selectedDeadline.day}/${_selectedDeadline.year}',
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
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
                            child: const Text('Change Date', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 6. Work Setup / Location
                    const Text(
                      'Work Setup / Location',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('🌐 Remote (Online)')),
                            selected: _locationType == 'Remote (Online)',
                            selectedColor: AppTheme.primaryBlue,
                            labelStyle: TextStyle(
                              color: _locationType == 'Remote (Online)' ? Colors.white : AppTheme.textDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            onSelected: (val) {
                              if (val) setState(() => _locationType = 'Remote (Online)');
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('🏛️ Campus Meetup')),
                            selected: _locationType == 'On-Campus (Santo Tomas)',
                            selectedColor: AppTheme.primaryBlue,
                            labelStyle: TextStyle(
                              color: _locationType == 'On-Campus (Santo Tomas)' ? Colors.white : AppTheme.textDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            onSelected: (val) {
                              if (val) setState(() => _locationType = 'On-Campus (Santo Tomas)');
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // 7. Reference Photo / Attachment (Optional)
                    const Text(
                      'Reference Attachment / Sketch (Optional)',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 6),
                    if (_referenceImageBytes != null)
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              _referenceImageBytes!,
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.close, color: Colors.white, size: 18),
                                onPressed: () {
                                  setState(() {
                                    _referenceImageBytes = null;
                                    _referenceImageUrl = '';
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      InkWell(
                        onTap: _isUploadingImage ? null : _pickReferenceImage,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFCBD5E1), style: BorderStyle.solid),
                          ),
                          child: Column(
                            children: [
                              _isUploadingImage
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.add_photo_alternate_outlined, size: 32, color: AppTheme.primaryBlue),
                              const SizedBox(height: 6),
                              Text(
                                _isUploadingImage ? 'Uploading reference photo...' : 'Tap to upload reference image / sketch',
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                              ),
                              const SizedBox(height: 2),
                              const Text('PNG, JPG up to 25MB', style: TextStyle(fontSize: 11, color: AppTheme.textLight)),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 28),

                    // 8. Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
                        label: const Text(
                          'Post Commission Task (₱)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        onPressed: _isSubmitting ? null : _submitCommission,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
