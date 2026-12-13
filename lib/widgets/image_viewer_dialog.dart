import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Full-screen Image Viewer / Lightbox dialog for CommissionHub.
/// Allows full-screen pan & zoom, shows user captions/prompts, and
/// prevents accidental re-upload prompts when tapping photos.
class ImageViewerDialog extends StatelessWidget {
  final String? imageUrl;
  final Uint8List? imageBytes;
  final String? title;
  final String? caption;
  final VoidCallback? onEditCaption;
  final VoidCallback? onChangePhoto;
  final VoidCallback? onDelete;

  const ImageViewerDialog({
    super.key,
    this.imageUrl,
    this.imageBytes,
    this.title,
    this.caption,
    this.onEditCaption,
    this.onChangePhoto,
    this.onDelete,
  });

  /// Static helper to display the full image dialog
  static Future<void> show(
    BuildContext context, {
    String? imageUrl,
    Uint8List? imageBytes,
    String? title,
    String? caption,
    VoidCallback? onEditCaption,
    VoidCallback? onChangePhoto,
    VoidCallback? onDelete,
  }) {
    return showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      barrierDismissible: true,
      builder: (_) => ImageViewerDialog(
        imageUrl: imageUrl,
        imageBytes: imageBytes,
        title: title,
        caption: caption,
        onEditCaption: onEditCaption,
        onChangePhoto: onChangePhoto,
        onDelete: onDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasValidBytes = imageBytes != null && imageBytes!.isNotEmpty;
    final hasValidUrl = imageUrl != null &&
        imageUrl!.trim().isNotEmpty &&
        (imageUrl!.startsWith('http://') ||
            imageUrl!.startsWith('https://') ||
            imageUrl!.startsWith('blob:') ||
            imageUrl!.startsWith('data:'));

    Widget imageWidget;
    if (hasValidBytes) {
      imageWidget = Image.memory(
        imageBytes!,
        fit: BoxFit.contain,
      );
    } else if (hasValidUrl) {
      imageWidget = Image.network(
        imageUrl!,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: progress.expectedTotalBytes != null
                  ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                  : null,
              color: Colors.white,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.broken_image_outlined, size: 54, color: Colors.white54),
              SizedBox(height: 12),
              Text(
                'Unable to load full photo',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    } else {
      imageWidget = const Center(
        child: Icon(Icons.photo_outlined, size: 64, color: Colors.white54),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            // Center interactive zoomable image (Pinch-to-zoom / Pan)
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.5,
                clipBehavior: Clip.none,
                child: Hero(
                  tag: imageUrl ?? (imageBytes?.hashCode.toString() ?? 'full_photo_hero'),
                  child: imageWidget,
                ),
              ),
            ),

            // Top action bar
            Positioned(
              top: 10,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white, size: 22),
                      tooltip: 'Close full view',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (title != null && title!.isNotEmpty)
                    Expanded(
                      child: Text(
                        title!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    )
                  else
                    const Spacer(),
                  if (onEditCaption != null)
                    Container(
                      margin: const EdgeInsets.only(left: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.edit_note, color: Colors.white, size: 22),
                        tooltip: 'Edit Caption',
                        onPressed: onEditCaption,
                      ),
                    ),
                  if (onChangePhoto != null)
                    Container(
                      margin: const EdgeInsets.only(left: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.photo_camera_back_outlined, color: Colors.white, size: 20),
                        tooltip: 'Change / Replace Photo',
                        onPressed: onChangePhoto,
                      ),
                    ),
                  if (onDelete != null)
                    Container(
                      margin: const EdgeInsets.only(left: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                        tooltip: 'Remove',
                        onPressed: onDelete,
                      ),
                    ),
                ],
              ),
            ),

            // Bottom Prompt / Caption Card (Style inspired by Hinge/dating prompt cards as shown in screenshot!)
            if (caption != null && caption!.trim().isNotEmpty)
              Positioned(
                bottom: 24,
                left: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.format_quote, size: 16, color: AppTheme.primaryBlue),
                              SizedBox(width: 4),
                              Text(
                                'Sample Description',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryBlue,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          if (onEditCaption != null)
                            InkWell(
                              onTap: onEditCaption,
                              child: const Padding(
                                padding: EdgeInsets.all(2),
                                child: Text(
                                  'Edit Caption',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textMedium,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        caption!,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
