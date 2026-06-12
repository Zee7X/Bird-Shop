// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/bs_button.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header Custom Centered
            Padding(
              padding: EdgeInsets.fromLTRB(size.width * 0.06, size.height * 0.02, size.width * 0.06, size.height * 0.01),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => context.pop(),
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
                    'Keranjang Saya',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: AppColors.textPrimary,
                        ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Consumer<CartProvider>(
                builder: (context, cart, _) {
                  if (cart.items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_cart_outlined, size: size.width * 0.2, color: AppColors.textTertiary),
                          const SizedBox(height: 16),
                          const Text('Keranjang Anda Kosong'),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: EdgeInsets.fromLTRB(size.width * 0.06, size.height * 0.01, size.width * 0.06, size.height * 0.15),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, __) => SizedBox(height: size.height * 0.02),
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return Dismissible(
                        key: Key(item.product.id),
                        direction: DismissDirection.endToStart,
                        onDismissed: (direction) {
                          cart.removeFromCart(item.product.id);
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 25),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        child: Container(
                          padding: EdgeInsets.all(size.width * 0.03),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 15, offset: const Offset(0, 8))],
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: item.isSelected,
                                activeColor: AppColors.primary,
                                onChanged: (_) => cart.toggleSelection(item.product.id),
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: CachedNetworkImage(
                                  imageUrl: item.product.imageUrl ?? '',
                                  width: size.width * 0.2,
                                  height: size.width * 0.2,
                                  fit: BoxFit.cover,
                                  errorWidget: (context, _, __) => Container(
                                    color: AppColors.background,
                                    child: const Icon(Icons.flutter_dash_rounded, color: AppColors.textTertiary),
                                  ),
                                ),
                              ),
                              SizedBox(width: size.width * 0.04),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.product.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: size.width * 0.038)),
                                    Text(Formatters.formatCurrency(item.product.price), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.remove_circle_outline, size: 20),
                                          onPressed: () => cart.updateQuantity(item.product.id, item.quantity - 1),
                                        ),
                                        Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                        IconButton(
                                          icon: const Icon(Icons.add_circle_outline, size: 20, color: AppColors.primary),
                                          onPressed: () => cart.updateQuantity(item.product.id, item.quantity + 1),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(size.width * 0.06),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
        child: Consumer<CartProvider>(
          builder: (context, cart, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Bayar', style: TextStyle(fontWeight: FontWeight.w600)),
                  Text(Formatters.formatCurrency(cart.totalSelectedPrice), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                ],
              ),
              SizedBox(height: size.height * 0.02),
              BSButton(
                label: 'Checkout (${cart.selectedItems.length} Produk)',
                onPressed: cart.selectedItems.isEmpty ? null : () => context.push('/user/checkout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
