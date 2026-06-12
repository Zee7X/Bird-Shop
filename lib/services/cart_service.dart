import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/cart_provider.dart';

class CartService {
  final _client = Supabase.instance.client;

  Future<void> fetchCart(CartProvider provider) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    final data = await _client
        .from('cart')
        .select('*, products(*)')
        .eq('user_id', user.id);

    provider.syncFromDb(data as List<dynamic>);
  }

  Future<void> addToCart(String productId, int quantity) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    final existing = await _client
        .from('cart')
        .select()
        .eq('user_id', user.id)
        .eq('product_id', productId)
        .maybeSingle();

    if (existing != null) {
      await _client
          .from('cart')
          .update({'quantity': existing['quantity'] + quantity})
          .eq('id', existing['id']);
    } else {
      await _client.from('cart').insert({
        'user_id': user.id,
        'product_id': productId,
        'quantity': quantity,
      });
    }
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    if (quantity <= 0) {
      await _client.from('cart').delete().eq('user_id', user.id).eq('product_id', productId);
    } else {
      await _client.from('cart').update({'quantity': quantity}).eq('user_id', user.id).eq('product_id', productId);
    }
  }

  Future<void> removeFromCart(String productId) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    await _client.from('cart').delete().eq('user_id', user.id).eq('product_id', productId);
  }

  Future<void> clearCart() async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    await _client.from('cart').delete().eq('user_id', user.id);
  }
}
