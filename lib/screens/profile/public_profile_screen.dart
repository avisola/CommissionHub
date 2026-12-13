import 'package:material_ui/material_ui.dart';

import '../../models/user_profile.dart';
import '../../services/app_data_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/image_viewer_dialog.dart';
import '../../widgets/photo_placeholder.dart';
import '../../widgets/verified_badge.dart';

class PublicProfileScreen extends StatefulWidget {
  final String userId;
  final AppDataService dataService;

  const PublicProfileScreen({
    super.key,
    required this.userId,
    required this.dataService,
  });

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  late Future<UserProfile?> _profileFuture;
  Future<List<Map<String, dynamic>>>? _reviewsFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = widget.dataService.getPublicProfile(widget.userId);
  }

  void _retry() {
    setState(() {
      _profileFuture = widget.dataService.getPublicProfile(widget.userId);
      _reviewsFuture = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('User profile'),
        backgroundColor: Colors.white,
      ),
      body: FutureBuilder<UserProfile?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _loadError('Profile could not be loaded: ${snapshot.error}');
          }
          final profile = snapshot.data;
          if (profile == null) {
            return _loadError('This user profile is unavailable.');
          }
          _reviewsFuture ??= widget.dataService.getPublicReviews(profile.id);
          return _profileContent(profile);
        },
      ),
    );
  }

  Widget _loadError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_off_outlined, size: 44),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            TextButton(onPressed: _retry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }

  Widget _profileContent(UserProfile profile) {
    final portfolio = profile.portfolioPhotos
        .asMap()
        .entries
        .where((entry) => entry.value.isNotEmpty)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: profile.avatarUrl.isEmpty
                    ? null
                    : () => ImageViewerDialog.show(
                        context,
                        imageUrl: profile.avatarUrl,
                        title: profile.name,
                        caption: profile.title,
                      ),
                child: PhotoPlaceholder.avatar(
                  radius: 48,
                  imageUrl: profile.avatarUrl.isEmpty
                      ? null
                      : profile.avatarUrl,
                  icon: Icons.person_outline,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      profile.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                  if (profile.isCampusVerified) ...[
                    const SizedBox(width: 6),
                    const VerifiedBadge(size: 18),
                  ],
                ],
              ),
              if (profile.title.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  profile.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.primaryBlue),
                ),
              ],
              const SizedBox(height: 6),
              Text(
                [
                  if (profile.schoolName.isNotEmpty) profile.schoolName,
                  profile.role == UserRole.talent ? 'Talent' : 'Client',
                ].join(' · '),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textMedium),
              ),
              const SizedBox(height: 16),
              _reliabilitySummary(profile),
            ],
          ),
        ),
        if (profile.bio.isNotEmpty) ...[
          const SizedBox(height: 16),
          _section(
            title: 'About',
            child: Text(
              profile.bio,
              style: const TextStyle(height: 1.45, color: AppTheme.textDark),
            ),
          ),
        ],
        if (profile.employmentStatus.isNotEmpty ||
            profile.schoolLevel.isNotEmpty ||
            profile.aboutMeInterests.isNotEmpty) ...[
          const SizedBox(height: 16),
          _section(
            title: 'Background',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (profile.schoolLevel.isNotEmpty)
                  _infoChip(Icons.school_outlined, profile.schoolLevel),
                if (profile.employmentStatus.isNotEmpty)
                  _infoChip(Icons.work_outline, profile.employmentStatus),
                ...profile.aboutMeInterests.map(
                  (interest) => _infoChip(Icons.favorite_border, interest),
                ),
              ],
            ),
          ),
        ],
        if (profile.skillTags.isNotEmpty) ...[
          const SizedBox(height: 16),
          _section(
            title: 'Skills',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: profile.skillTags
                  .map((skill) => Chip(label: Text(skill)))
                  .toList(),
            ),
          ),
        ],
        if (portfolio.isNotEmpty) ...[
          const SizedBox(height: 16),
          _section(
            title: 'Portfolio',
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: portfolio.map((entry) {
                final caption = profile.getCaption(entry.key);
                return GestureDetector(
                  onTap: () => ImageViewerDialog.show(
                    context,
                    imageUrl: entry.value,
                    title: '${profile.name}\'s work',
                    caption: caption,
                  ),
                  child: PhotoPlaceholder.portfolio(
                    width: 104,
                    height: 92,
                    imageUrl: entry.value,
                    label: caption,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        const SizedBox(height: 16),
        _section(
          title: 'Reviews',
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _reviewsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Text('Reviews could not be loaded: ${snapshot.error}');
              }
              final reviews = snapshot.data ?? const [];
              if (reviews.isEmpty) {
                return const Text(
                  'No reviews yet. Verified project reviews will appear here.',
                  style: TextStyle(color: AppTheme.textMedium),
                );
              }
              return Column(children: reviews.map(_reviewCard).toList());
            },
          ),
        ),
      ],
    );
  }

  Widget _reliabilitySummary(UserProfile profile) {
    final hasReviews = profile.reviewsCount > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFFFFAD42), size: 24),
          const SizedBox(width: 6),
          Text(
            hasReviews ? profile.rating.toStringAsFixed(1) : 'New',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              hasReviews
                  ? '${profile.reviewsCount} verified project reviews'
                  : 'No reviews yet',
              style: const TextStyle(color: AppTheme.textMedium, fontSize: 12),
            ),
          ),
          Icon(
            profile.isCampusVerified
                ? Icons.verified_user_outlined
                : Icons.help_outline,
            color: profile.isCampusVerified
                ? AppTheme.campusVerifiedGreen
                : AppTheme.textLight,
            size: 20,
          ),
          const SizedBox(width: 5),
          Text(
            profile.isCampusVerified ? 'Verified' : 'Unverified',
            style: TextStyle(
              color: profile.isCampusVerified
                  ? AppTheme.campusVerifiedGreen
                  : AppTheme.textMedium,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewCard(Map<String, dynamic> review) {
    final rating = (review['rating'] as num?)?.toInt() ?? 0;
    final date = DateTime.tryParse(review['created_at']?.toString() ?? '');
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review['reviewer_name']?.toString() ?? 'Campus member',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (date != null)
                Text(
                  '${date.day}/${date.month}/${date.year}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMedium,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: List.generate(
              5,
              (index) => Icon(
                index < rating ? Icons.star_rounded : Icons.star_outline,
                color: const Color(0xFFFFAD42),
                size: 16,
              ),
            ),
          ),
          if ((review['comment']?.toString() ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              review['comment'].toString(),
              style: const TextStyle(color: AppTheme.textDark, height: 1.35),
            ),
          ],
        ],
      ),
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
