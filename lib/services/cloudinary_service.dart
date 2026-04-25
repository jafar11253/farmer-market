import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CloudinaryService {
  // ⚠️ IMPORTANT: Replace these with your actual Cloudinary credentials
  // Get these from: https://cloudinary.com/console/settings/
  static const String cloudName = 'dvmahnmc1'; // ✅ Your cloud name
  static const String uploadPreset = 'farmer_market'; // ✅ Your upload preset (UNSIGNED)

  /// Upload image to Cloudinary using direct HTTP
  /// This is more reliable for mobile uploads
  /// Returns the secure HTTPS URL of the uploaded image
  Future<String?> uploadImage(File imageFile) async {
    try {
      print('🚀 Starting Cloudinary upload...');
      print('📁 File path: ${imageFile.path}');
      print('☁️ Cloud Name: $cloudName');
      print('🔑 Upload Preset: $uploadPreset');

      // Create the upload request
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );

      // Create multipart request
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = uploadPreset // ✅ CRITICAL: This enables unsigned upload
        ..fields['folder'] = 'farmer_market/products'
        ..fields['tags'] = 'product,farmer_market'
        ..fields['resource_type'] = 'auto'
        ..files.add(
          await http.MultipartFile.fromPath('file', imageFile.path),
        );

      print('📤 Sending request to Cloudinary...');
      final response = await request.send().timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          print('❌ Upload timeout after 60 seconds');
          throw Exception('Upload timeout');
        },
      );

      final responseBody = await response.stream.bytesToString();
      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: $responseBody');

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(responseBody);
        final secureUrl = jsonResponse['secure_url'] as String?;

        if (secureUrl != null) {
          print('✅ Upload successful! URL: $secureUrl');
          return secureUrl;
        } else {
          print('❌ No URL in response');
          return null;
        }
      } else {
        print('❌ Upload failed with status: ${response.statusCode}');
        print('Error: $responseBody');
        return null;
      }
    } catch (e) {
      print('❌ Error uploading image: $e');
      print('Stack trace: ${StackTrace.current}');
      return null;
    }
  }

  /// Upload image with custom parameters
  Future<String?> uploadImageWithParams(
    File imageFile, {
    String? folder,
    List<String>? tags,
  }) async {
    try {
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );

      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = uploadPreset // ✅ CRITICAL
        ..fields['folder'] = folder ?? 'farmer_market/products'
        ..fields['tags'] = (tags ?? ['product', 'farmer_market']).join(',')
        ..fields['resource_type'] = 'auto'
        ..files.add(
          await http.MultipartFile.fromPath('file', imageFile.path),
        );

      final response = await request.send().timeout(
        const Duration(seconds: 60),
      );

      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(responseBody);
        return jsonResponse['secure_url'] as String?;
      } else {
        print('❌ Upload failed: $responseBody');
        return null;
      }
    } catch (e) {
      print('❌ Error uploading image: $e');
      return null;
    }
  }

  /// Delete image from Cloudinary (optional)
  Future<bool> deleteImage(String publicId) async {
    try {
      // This requires authentication token
      // For now, you can implement this if needed
      print('Delete functionality requires additional setup');
      return false;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }
}
