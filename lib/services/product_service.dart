import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';

class ProductService {
  final _client = Supabase.instance.client;

  Stream<List<ProductModel>> watchProducts({String? category}) {
    var query = _client
        .from('products')
        .stream(primaryKey: ['id'])
        .eq('is_active', true)
        .order('created_at', ascending: false);
    // Filter kategori dilakukan di Dart setelah stream
    return query.map((rows) {
      final products = rows.map(ProductModel.fromMap).toList();
      if (category != null && category.isNotEmpty) {
        return products.where((p) => p.category == category).toList();
      }
      return products;
    });
  }

  Stream<List<ProductModel>> watchAllProductsForAdmin() {
    return _client
        .from('products')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(ProductModel.fromMap).toList());
  }

  Future<ProductModel?> getProductById(String id) async {
    try {
      final res = await _client.from('products').select().eq('id', id).single();
      return ProductModel.fromMap(res);
    } catch (e) {
      return null;
    }
  }

  Future<void> addProduct(ProductModel product) async {
    try {
      await _client.from('products').insert(product.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProduct(ProductModel product) async {
    try {
      await _client.from('products').update(product.toMap()).eq('id', product.id);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _client.from('products').delete().eq('id', id);
    } catch (e) {
      rethrow;
    }
  }
}
