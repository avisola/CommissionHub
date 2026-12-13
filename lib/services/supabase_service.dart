import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  SupabaseClient get client => Supabase.instance.client;

  String userImagePath(String filename) {
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Sign in before uploading an image.');
    }
    return '$userId/$filename';
  }

  // Pick an image from device gallery
  Future<Uint8List?> pickImage() async {
    try {
      final picker = ImagePicker();
      // On Web, omitting maxWidth/maxHeight/imageQuality avoids canvas resize failures
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return null;
      return await image.readAsBytes();
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  // Detect image mime type from header magic bytes
  String detectMimeType(Uint8List bytes) {
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'image/png';
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (bytes.length >= 4 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46) {
      return 'image/webp';
    }
    return 'image/jpeg';
  }

  // Upload image to Supabase Storage
  Future<String> uploadImage({
    required String bucketName,
    required String filePath,
    required Uint8List bytes,
    String? contentType,
  }) async {
    return uploadPicture(
      bucketName: bucketName,
      filePath: filePath,
      bytes: bytes,
      contentType: contentType,
    );
  }

  // Upload picture to Supabase Storage and get public URL
  Future<String> uploadPicture({
    required String bucketName,
    required String filePath,
    required Uint8List bytes,
    String? contentType,
  }) async {
    final effectiveContentType = contentType ?? detectMimeType(bytes);

    // Automatically match the bucket name created in user's Supabase dashboard
    // (e.g. 'avatar' vs 'avatars', 'portfolio' vs 'portfolios', 'id-document' vs 'id-documents')
    final List<String> candidateBuckets = [
      if (bucketName == 'avatars' || bucketName == 'avatar') ...[
        'avatars',
        'avatar',
      ] else if (bucketName == 'id-documents' ||
          bucketName == 'id-document') ...[
        'id-document',
        'id-documents',
      ] else if (bucketName == 'portfolio' || bucketName == 'portfolios') ...[
        'portfolio',
        'portfolios',
      ] else if (bucketName == 'commissions' || bucketName == 'commission') ...[
        'commissions',
        'commission',
      ] else
        bucketName,
    ];

    Object? lastError;

    for (final bucket in candidateBuckets) {
      try {
        await client.storage
            .from(bucket)
            .uploadBinary(
              filePath,
              bytes,
              fileOptions: FileOptions(
                upsert: true,
                contentType: effectiveContentType,
              ),
            );

        // Get the downloadable public URL
        final publicUrl = client.storage.from(bucket).getPublicUrl(filePath);
        debugPrint('Upload successful to bucket "$bucket": $publicUrl');
        return publicUrl;
      } catch (e) {
        lastError = e;
        debugPrint('Upload attempt to bucket "$bucket" failed: $e');
      }
    }

    throw StateError(
      'Image upload to "$bucketName" failed. Last storage error: $lastError',
    );
  }

  Future<Map<String, String>> uploadIdentityDocuments({
    Uint8List? frontBytes,
    Uint8List? backBytes,
  }) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Sign in before uploading identity documents.');
    }

    final uploaded = <String, String>{};
    for (final entry in <String, Uint8List?>{
      'front': frontBytes,
      'back': backBytes,
    }.entries) {
      final bytes = entry.value;
      if (bytes == null) continue;

      final path =
          '$userId/id_${entry.key}_${DateTime.now().millisecondsSinceEpoch}';
      await client.storage
          .from('commissionhub-id-documents')
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: detectMimeType(bytes),
            ),
          );
      uploaded['id_${entry.key}_url'] = path;
    }
    return uploaded;
  }

  // Save profile data into PostgreSQL table
  Future<bool> saveProfile(Map<String, dynamic> profileData) async {
    final user = client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in before saving a profile.');
    }
    await client.rpc(
      'update_own_profile',
      params: {'p_profile_data': profileData},
    );
    return true;
  }

  // Fetch current user profile
  Future<Map<String, dynamic>?> fetchProfile(String userId) async {
    return client
        .from('profiles')
        .select(
          'id,full_name,age,birthday,role,avatar_url,school_level,school_name,employment_status,title,bio,rate_or_budget,about_me_interests,skill_tags,portfolio_urls,portfolio_captions,is_verified,rating,reviews_count,created_at',
        )
        .eq('id', userId)
        .maybeSingle();
  }
}
