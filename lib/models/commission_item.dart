class CommissionItem {
  final String id;
  final String? clientId;
  final String title;
  final String description;
  final String category; // Coding, Design, Tutoring, Writing, Translation, Tech Help
  final double budget;
  final String budgetType; // "Fixed Escrow" or "Hourly"
  final String clientName;
  final String clientAvatar;
  final bool isPhotoVerified;
  final bool isCampusVerified;
  final String campusName; // e.g. "BSU 2028", "UST"
  final List<String> skillTags; // e.g. ["#FIGMA", "#BRANDING"]
  final String deadline; // e.g. "Due: Nov 24, 2026"
  final int currentBids;
  final String coverImageUrl;
  final String location; // "Remote" or "Local • Santo Tomas"
  final bool isEscrowGuaranteed;

  CommissionItem({
    required this.id,
    this.clientId,
    required this.title,
    required this.description,
    required this.category,
    required this.budget,
    required this.budgetType,
    required this.clientName,
    required this.clientAvatar,
    required this.isPhotoVerified,
    required this.isCampusVerified,
    required this.campusName,
    required this.skillTags,
    required this.deadline,
    required this.currentBids,
    required this.coverImageUrl,
    required this.location,
    this.isEscrowGuaranteed = true,
  });

  factory CommissionItem.fromMap(Map<String, dynamic> data) {
    final budget = data['budget'];
    final tags = data['skill_tags'];
    return CommissionItem(
      id: data['id']?.toString() ?? '',
      clientId: data['client_id']?.toString(),
      title: data['title']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      category: data['category']?.toString() ?? 'Other',
      budget: budget is num ? budget.toDouble() : double.tryParse('$budget') ?? 0,
      budgetType: data['budget_type']?.toString() ?? 'Fixed Rate (₱)',
      clientName: data['client_name']?.toString() ?? 'Campus client',
      clientAvatar: data['client_avatar']?.toString() ?? '',
      isPhotoVerified: data['is_photo_verified'] == true,
      isCampusVerified: data['is_campus_verified'] == true,
      campusName: data['campus_name']?.toString() ?? 'Campus not specified',
      skillTags: tags is List ? tags.map((tag) => tag.toString()).toList() : const [],
      deadline: data['deadline'] == null ? 'Flexible deadline' : 'Due: ${data['deadline']}',
      currentBids: (data['current_bids'] as num?)?.toInt() ?? 0,
      coverImageUrl: data['cover_image_url']?.toString() ?? '',
      location: data['location']?.toString() ?? 'Remote',
      isEscrowGuaranteed: false,
    );
  }
}
