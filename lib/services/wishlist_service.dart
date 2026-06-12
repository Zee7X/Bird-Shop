// ignore_for_file: avoid_print

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';

class WishlistService {
  final _client = Supabase.instance.client;

  Future<List<ProductModel>> getWishlist(String userId) async {
    try {
      final res = await _client
          .from('wishlist')
          .select('products(*)')
          .eq('user_id', userId);

      final List<dynamic> data = res as List<dynamic>;
      return data.map((item) => ProductModel.fromMap(item['products'])).toList();
    } catch (e) {
      print('Error getting wishlist: $e');
      return [];
    }
  }

  Future<void> addToWishlist(String userId, String productId) async {
    try {
      await _client.from('wishlist').insert({
        'user_id': userId,
        'product_id': productId,
      });
    } catch (e) {
      print('Error adding to wishlist: $e');
    }
  }

  Future<void> removeFromWishlist(String userId, String productId) async {
    try {
      await _client
          .from('wishlist')
          .delete()
          .eq('user_id', userId)
          .eq('product_id', productId);
    } catch (e) {
      print('Error removing from wishlist: $e');
    }
  }
}
