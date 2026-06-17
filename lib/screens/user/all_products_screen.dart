// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../main.dart';

class AllProductsScreen extends StatefulWidget {
  final String? initialCategory;
  const AllProductsScreen({super.key, this.initialCategory});

  @override
  State<AllProductsScreen> createState() => _AllProductsScreenState();
}

class _AllProductsScreenState extends State<AllProductsScreen> {
  final ProductService _productService = ProductService();
  late String _selectedCategory;
  late Stream<List<ProductModel>> _productsStream;
  String _searchQuery = '';

  final List<Map<String, String>> _categories = [
    {'id': '', 'name': 'Semua'},
    {'id': 'burung', 'name': 'Burung'},
    {'id': 'pakan', 'name': 'Pakan'},
    {'id': 'aksesoris', 'name': 'Aksesoris'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory ?? '';
    _productsStream = _productService.watchProducts(category: _selectedCategory);
  }

  void _updateCategory(String categoryId) {
    setState(() {
      _selectedCategory = categoryId;
      _productsStream = _productService.watchProducts(category: _selectedCategory);
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.fromLTRB(size.width * 0.065, size.height * 0.02, size.width * 0.065, size.height * 0.01),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/user');
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.arrow_back_rounded, size: 22, color: AppColors.textPrimary),
                          ),
                        ),
                      ),
                      Text(
                        'Semua Produk',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: AppColors.textPrimary,
                            ),
                      ),
                    ],
                  ),
                  SizedBox(height: size.height * 0.02),
                  Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, size: 20, color: AppColors.textTertiary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                            style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                            decoration: const InputDecoration(
                              hintText: 'Cari produk favoritmu...',
                              hintStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Categories
            SizedBox(
              height: 38,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: size.width * 0.065),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat['id'];
                  return GestureDetector(
                    onTap: () => _updateCategory(cat['id']!),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isSelected ? AppColors.primary : Colors.black.withValues(alpha: 0.05)),
                      ),
                      child: Center(
                        child: Text(
                          cat['name']!,
                          style: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            // Product Grid
            Expanded(
              child: StreamBuilder<List<ProductModel>>(
                stream: _productsStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                  }

                  var products = snapshot.data ?? [];
                  if (_searchQuery.isNotEmpty) {
                    products = products.where((p) => p.name.toLowerCase().contains(_searchQuery)).toList();
                  }

                  if (products.isEmpty) {
                    return const Center(child: Text('Produk tidak ditemukan.'));
                  }

                  return GridView.builder(
                    padding: EdgeInsets.all(size.width * 0.065),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.70,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return _buildProductCard(context, product, size);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, ProductModel product, Size size) {
    return GestureDetector(
      onTap: () => context.push('/user/product/${product.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 15, offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CachedNetworkImage(
                        imageUrl: product.imageUrl ?? '',
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.background,
                          child: const Icon(Icons.flutter_dash_rounded, color: AppColors.textTertiary, size: 40),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 15,
                    right: 15,
                    child: Consumer<WishlistProvider>(
                      builder: (context, wishlist, _) {
                        final isAdded = wishlist.isWishlisted(product.id);
                        return GestureDetector(
                          onTap: () async {
                            await wishlist.toggleWishlist(product);
                            messengerKey.currentState?.hideCurrentSnackBar();
                            messengerKey.currentState?.showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    Icon(
                                      isAdded ? Icons.heart_broken_rounded : Icons.favorite_rounded,
                                      color: isAdded ? AppColors.textPrimary : Colors.red,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      isAdded ? 'Dihapus dari wishlist' : 'Ditambah ke wishlist! ❤️',
                                      style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                                backgroundColor: Colors.white,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                margin: EdgeInsets.only(
                                  bottom: size.height - 160,
                                  left: 25,
                                  right: 25,
                                ),
                                duration: const Duration(seconds: 2),
                                elevation: 10,
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), shape: BoxShape.circle),
                            child: Icon(
                              isAdded ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              size: 16,
                              color: isAdded ? Colors.red : AppColors.textTertiary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(Formatters.formatCurrency(product.price), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                      GestureDetector(
                        onTap: () async {
                          await context.read<CartProvider>().addToCart(product);
                          messengerKey.currentState?.hideCurrentSnackBar();
                          messengerKey.currentState?.showSnackBar(
                            SnackBar(
                              content: const Row(
                                children: [
                                  Icon(Icons.check_circle_outline_rounded, color: AppColors.primary, size: 20),
                                  SizedBox(width: 12),
                                  Text('Produk masuk keranjang! 🛒', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                                ],
                              ),
                              backgroundColor: Colors.white,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              margin: EdgeInsets.only(
                                bottom: size.height - 160,
                                left: 25,
                                right: 25,
                              ),
                              duration: const Duration(seconds: 2),
                              elevation: 10,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                          child: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
