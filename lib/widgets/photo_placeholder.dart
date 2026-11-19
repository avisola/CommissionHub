import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Clean photo placeholder widget for CommissionHub.
/// Leaves photo placeholders blank/styled cleanly until the database is connected.
class PhotoPlaceholder extends StatelessWidget {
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
    double width = 90,
    double height = 90,
    String label = 'Portfolio',
    VoidCallback? onTap,
  }) {
    return PhotoPlaceholder(
      key: key,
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
    double? width = double.infinity,
    double height = 130,
    String label = 'Task Preview Placeholder',
    VoidCallback? onTap,
  }) {
    return PhotoPlaceholder(
      key: key,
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
    required String label,
    String subtitle = 'Tap to select document (Pending DB)',
    bool isUploaded = false,
    VoidCallback? onTap,
  }) {
    return PhotoPlaceholder(
      key: key,
      width: double.infinity,
      height: 120,
      icon: isUploaded ? Icons.check_circle_outline : Icons.badge_outlined,
      iconSize: 30,
      label: label,
      subtitle: isUploaded ? 'ID Photo Attached (Blank Placeholder)' : subtitle,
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

    final content = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: effectiveBg,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : effectiveBorderRadius,
        border: Border.all(color: effectiveBorder, width: 1.2),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: iconSize,
              color: const Color(0xFF64748B),
            ),
            if (label != null && !isCircle) ...[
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
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: isCircle ? BorderRadius.circular(radius ?? 100) : effectiveBorderRadius,
        child: content,
      );
    }
    return content;
  }
}
