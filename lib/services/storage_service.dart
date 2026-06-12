import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final _client = Supabase.instance.client;

  Future<String> uploadProductImage(String productId, XFile imageFile) async {
    try {
      final fileName = '$productId.jpg';
      final bytes = await imageFile.readAsBytes();
      
      await _client.storage
          .from('product-images')
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      final downloadUrl = _client.storage.from('product-images').getPublicUrl(fileName);
      return downloadUrl;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteProductImage(String imageUrl) async {
    try {
      // Basic extraction of filename from URL assuming standard Supabase format
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      if (pathSegments.isNotEmpty) {
        final fileName = pathSegments.last;
        await _client.storage.from('product-images').remove([fileName]);
      }
    } catch (e) {
      rethrow;
    }
  }
}
