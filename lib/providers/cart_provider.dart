import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../services/cart_service.dart';

class CartItem {
  final ProductModel product;
  int quantity;
  bool isSelected;

  CartItem({required this.product, this.quantity = 1, this.isSelected = true});
}

class CartProvider extends ChangeNotifier {
  final CartService _cartService = CartService();
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  List<CartItem> get selectedItems => _items.where((item) => item.isSelected).toList();

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalSelectedPrice =>
      selectedItems.fold(0, (sum, item) => sum + (item.product.price * item.quantity));

  Future<void> loadCart() async {
    await _cartService.fetchCart(this);
  }

  void syncFromDb(List<dynamic> dbItems) {
    _items.clear();
    for (var item in dbItems) {
      final productMap = item['products'] as Map<String, dynamic>;
      _items.add(CartItem(
        product: ProductModel.fromMap(productMap),
        quantity: item['quantity'],
        isSelected: true,
      ));
    }
    notifyListeners();
  }

  void toggleSelection(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _items[index].isSelected = !_items[index].isSelected;
      notifyListeners();
    }
  }

  Future<void> addToCart(ProductModel product) async {
    final existingIndex = _items.indexWhere((item) => item.product.id == product.id);

    if (existingIndex >= 0) {
      _items[existingIndex].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
    await _cartService.addToCart(product.id, 1);
  }

  Future<void> removeFromCart(String productId) async {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
    await _cartService.removeFromCart(productId);
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (quantity > 0) {
        _items[index].quantity = quantity;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
      await _cartService.updateQuantity(productId, quantity);
    }
  }

  Future<void> clearCart() async {
    _items.clear();
    notifyListeners();
    await _cartService.clearCart();
  }

  List<OrderItem> getOrderItems() {
    return _items.where((item) => item.isSelected).map((item) {
      return OrderItem(
        productId: item.product.id,
        name: item.product.name,
        price: item.product.price,
        quantity: item.quantity,
      );
    }).toList();
  }
}
