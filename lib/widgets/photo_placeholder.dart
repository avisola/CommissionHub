import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Clean photo placeholder widget for CommissionHub.
/// Displays the image when an imageBytes or imageUrl is provided, or a clean placeholder if blank.
class PhotoPlaceholder extends StatelessWidget {
  final String? imageUrl;
  final Uint8List? imageBytes;
  final double? width;
  final double? height;
  final double? radius;
  final bool isCircle;
  final IconData icon;
  final double iconSize;
  final String? label;
  final String? subtitle;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  const PhotoPlaceholder({
    super.key,
    this.imageUrl,
    this.imageBytes,
    this.width,
    this.height,
    this.radius,
    this.isCircle = false,
    this.icon = Icons.photo_outlined,
    this.iconSize = 24,
    this.label,
    this.subtitle,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  /// Circular avatar placeholder
  factory PhotoPlaceholder.avatar({
    Key? key,
    String? imageUrl,
    Uint8List? imageBytes,
    double radius = 24,
    IconData icon = Icons.person,
    double? iconSize,
    String? label,
    Color? backgroundColor,
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    return PhotoPlaceholder(
      key: key,
      imageUrl: imageUrl,
      imageBytes: imageBytes,
      isCircle: true,
      width: radius * 2,
      height: radius * 2,
      radius: radius,
      icon: icon,
      iconSize: iconSize ?? (radius * 0.9),
      label: label,
      backgroundColor: backgroundColor ?? const Color(0xFFE2E8F0),
      onTap: onTap,
    );
  }

  /// Portfolio tile placeholder
  factory PhotoPlaceholder.portfolio({
    Key? key,
    String? imageUrl,
    Uint8List? imageBytes,
    double width = 90,
    double height = 90,
    String label = 'Portfolio',
    VoidCallback? onTap,
  }) {
    return PhotoPlaceholder(
      key: key,
      imageUrl: imageUrl,
      imageBytes: imageBytes,
      width: width,
      height: height,
      icon: Icons.image_outlined,
      iconSize: 26,
      label: label,
      borderRadius: BorderRadius.circular(12),
      backgroundColor: const Color(0xFFF1F5F9),
      borderColor: const Color(0xFFCBD5E1),
      onTap: onTap,
    );
  }

  /// Commission item cover placeholder
  factory PhotoPlaceholder.cover({
    Key? key,
    String? imageUrl,
    Uint8List? imageBytes,
    double? width = double.infinity,
    double height = 130,
    String label = 'Task Preview Placeholder',
    VoidCallback? onTap,
  }) {
    return PhotoPlaceholder(
      key: key,
      imageUrl: imageUrl,
      imageBytes: imageBytes,
      width: width,
      height: height,
      icon: Icons.image_outlined,
      iconSize: 32,
      label: label,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      backgroundColor: const Color(0xFFF1F5F9),
      borderColor: const Color(0xFFE2E8F0),
      onTap: onTap,
    );
  }

  /// ID Card upload placeholder
  factory PhotoPlaceholder.idUpload({
    Key? key,
    String? imageUrl,
    Uint8List? imageBytes,
    required String label,
    String subtitle = 'Tap to select document',
    bool isUploaded = false,
    VoidCallback? onTap,
  }) {
    return PhotoPlaceholder(
      key: key,
      imageUrl: imageUrl,
      imageBytes: imageBytes,
      width: double.infinity,
      height: 120,
      icon: isUploaded ? Icons.check_circle_outline : Icons.badge_outlined,
      iconSize: 30,
      label: label,
      subtitle: isUploaded ? 'ID Photo Attached ✅' : subtitle,
      borderRadius: BorderRadius.circular(12),
      backgroundColor: isUploaded ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC),
      borderColor: isUploaded ? AppTheme.campusVerifiedGreen : const Color(0xFFCBD5E1),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveBorderRadius = isCircle
        ? BorderRadius.circular(radius ?? 100)
        : (borderRadius ?? BorderRadius.circular(12));

    final effectiveBg = backgroundColor ?? const Color(0xFFF1F5F9);
    final effectiveBorder = borderColor ?? const Color(0xFFE2E8F0);

    final hasValidBytes = imageBytes != null && imageBytes!.isNotEmpty;
    final hasValidImage = imageUrl != null &&
        imageUrl!.trim().isNotEmpty &&
        (imageUrl!.startsWith('http://') || imageUrl!.startsWith('https://') || imageUrl!.startsWith('blob:') || imageUrl!.startsWith('data:'));

    Widget body;
    if (hasValidBytes) {
      body = Image.memory(
        imageBytes!,
        width: width,
        height: height,
        fit: BoxFit.cover,
      );
    } else if (hasValidImage) {
      body = Image.network(
        imageUrl!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholderContent(),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.primaryBlue,
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
      );
    } else {
      body = _buildPlaceholderContent();
    }

    final container = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: effectiveBg,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : effectiveBorderRadius,
        border: Border.all(color: effectiveBorder, width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: isCircle ? BorderRadius.circular(radius ?? 100) : effectiveBorderRadius,
        child: body,
      ),
    );

    if (onTap != null) {
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: container,
        ),
      );
    }
    return container;
  }

  Widget _buildPlaceholderContent() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: iconSize,
            color: const Color(0xFF64748B),
          ),
          if (label != null && label!.isNotEmpty && !isCircle) ...[
            const SizedBox(height: 6),
            Text(
              label!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475569),
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (subtitle != null && !isCircle) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 10.5,
                color: Color(0xFF94A3B8),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
