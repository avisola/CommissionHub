import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class CompletionRingAvatar extends StatelessWidget {
  final String imageUrl;
  final int percentage;
  final double radius;
  final VoidCallback? onTap;

  const CompletionRingAvatar({
    super.key,
    required this.imageUrl,
    required this.percentage,
    this.radius = 42,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Circular progress ring
          SizedBox(
            width: radius * 2 + 10,
            height: radius * 2 + 10,
            child: CircularProgressIndicator(
              value: percentage / 100,
              strokeWidth: 3.5,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
            ),
          ),
          // Profile image
          CircleAvatar(
            radius: radius,
            backgroundColor: const Color(0xFFE2E8F0),
            backgroundImage: (imageUrl.isNotEmpty && (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')))
                ? NetworkImage(imageUrl)
                : null,
            child: (imageUrl.isEmpty || (!imageUrl.startsWith('http://') && !imageUrl.startsWith('https://')))
                ? Icon(Icons.person, size: radius * 0.9, color: const Color(0xFF64748B))
                : null,
          ),
          // Percentage pill at bottom
          Positioned(
            bottom: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                '$percentage%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
