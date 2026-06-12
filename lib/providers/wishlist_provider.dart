import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/wishlist_service.dart';
import '../services/auth_service.dart';

class WishlistProvider extends ChangeNotifier {
  final List<ProductModel> _items = [];
  final WishlistService _wishlistService = WishlistService();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  List<ProductModel> get items => _items;
  bool get isLoading => _isLoading;

  Future<void> loadWishlist() async {
    final user = _authService.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final remoteWishlist = await _wishlistService.getWishlist(user.id);
      _items.clear();
      _items.addAll(remoteWishlist);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleWishlist(ProductModel product) async {
    final user = _authService.currentUser;
    if (user == null) return;

    final index = _items.indexWhere((item) => item.id == product.id);
    if (index >= 0) {
      _items.removeAt(index);
      notifyListeners();
      await _wishlistService.removeFromWishlist(user.id, product.id);
    } else {
      _items.add(product);
      notifyListeners();
      await _wishlistService.addToWishlist(user.id, product.id);
    }
  }

  bool isWishlisted(String productId) {
    return _items.any((item) => item.id == productId);
  }

  void clearWishlist() {
    _items.clear();
    notifyListeners();
  }
}
