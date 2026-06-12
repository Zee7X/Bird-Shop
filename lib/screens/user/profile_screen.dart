// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/notification_provider.dart';
import '../../services/auth_service.dart';
import '../../services/order_service.dart';
import '../../services/wishlist_service.dart';
import '../../models/user_model.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final user = authService.currentUser;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header title
              Padding(
                padding: EdgeInsets.fromLTRB(
                  size.width * 0.065,
                  size.height * 0.025,
                  size.width * 0.065,
                  size.height * 0.015,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Profil',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Informasi & pengaturan akun',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // User Info Block (Name & Email)
              Center(
                child: FutureBuilder<UserModel?>(
                  future: user != null ? authService.getUserData(user.id) : Future.value(null),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.primary),
                      );
                    }

                    final userData = snapshot.data;
                    final displayName = userData?.name ?? 'User';
                    final displayEmail = userData?.email ?? user?.email ?? '-';
                    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U';

                    return Column(
                      children: [
                        // Stylized Initial Avatar
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [AppColors.primary, Color(0xFFFDBA74)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              initial,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          displayName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontSize: size.width * 0.05,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          displayEmail,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                        ),
                        const SizedBox(height: 24),
                        // Stats Row
                        if (user != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 25),
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: StreamBuilder<List<dynamic>>(
                                      stream: OrderService().watchUserOrders(user.id),
                                      builder: (context, snapshot) {
                                        final count = snapshot.data?.length ?? 0;
                                        return _buildStatCard(
                                          context: context,
                                          label: 'Pesanan Saya',
                                          value: '$count',
                                          icon: Icons.shopping_bag_outlined,
                                          onTap: () => context.go('/user/orders'),
                                        );
                                      }
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: FutureBuilder<List<dynamic>>(
                                      future: WishlistService().getWishlist(user.id),
                                      builder: (context, snapshot) {
                                        final count = snapshot.data?.length ?? 0;
                                        return _buildStatCard(
                                          context: context,
                                          label: 'Wishlist',
                                          value: '$count',
                                          icon: Icons.favorite_border_rounded,
                                          onTap: () => context.go('/user/wishlist'),
                                        );
                                      }
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 30),

              // Menu Items List
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PENGATURAN & AKTIVITAS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildProfileItem(
                      context: context,
                      icon: Icons.notifications_none_rounded,
                      title: 'Notifikasi',
                      onTap: () => context.push('/user/notifications'),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'DUKUNGAN',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildProfileItem(
                      context: context,
                      icon: Icons.help_outline_rounded,
                      title: 'Pusat Bantuan',
                      onTap: () => context.push('/user/help-center'),
                    ),
                    _buildProfileItem(
                      context: context,
                      icon: Icons.logout_rounded,
                      title: 'Keluar',
                      color: Colors.red,
                      onTap: () async {
                        await authService.logout();
                        if (context.mounted) {
                          context.read<NotificationProvider>().clear();
                          context.go('/login');
                        }
                      },
                    ),
                    // App Version Footer
                    const SizedBox(height: 40),
                    const Center(
                      child: Column(
                        children: [
                          Text(
                            'Bird Shop App',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Versi 1.0.0',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: color ?? AppColors.textPrimary),
        title: Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: color ?? AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: color ?? AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        value,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
