import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../main.dart';

class ProductGrid extends StatelessWidget {
  final List<ProductModel> products;

  const ProductGrid({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _ProductItem(product: products[index]),
          childCount: products.length,
        ),
      ),
    );
  }
}

class _ProductItem extends StatelessWidget {
  final ProductModel product;
  const _ProductItem({required this.product});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: () => context.push('/user/product/${product.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 15, offset: const Offset(0, 10)),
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
                        placeholder: (context, url) => Container(
                          color: AppColors.background,
                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
                        ),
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
                  Text(
                    product.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        Formatters.formatCurrency(product.price),
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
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
