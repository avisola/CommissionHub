class CommissionItem {
  final String id;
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
}
