// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/notification_provider.dart';
import '../../services/auth_service.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  void _showSnackBar(
    BuildContext context,
    String message,
    IconData icon,
    Color color,
  ) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.white,
        margin: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).size.height - 160,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 8,
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final authService = AuthService();
    final user = authService.currentUser;

    if (user != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<NotificationProvider>().init(user.id);
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Custom Centered App Bar
            Padding(
              padding: EdgeInsets.fromLTRB(size.width * 0.065,
                  size.height * 0.02, size.width * 0.065, size.height * 0.01),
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
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                            size: 22, color: AppColors.textPrimary),
                      ),
                    ),
                  ),
                  Text(
                    'Notifikasi',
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
              child: user == null
                  ? const Center(child: Text('Silakan login.'))
                  : Consumer<NotificationProvider>(
                      builder: (context, provider, _) {
                        final notifications = provider.notifications;

                        if (notifications.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.notifications_none_rounded,
                                    size: 80,
                                    color: AppColors.textTertiary
                                        .withValues(alpha: 0.5)),
                                const SizedBox(height: 16),
                                Text('Belum ada notifikasi',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                            color: AppColors.textSecondary)),
                              ],
                            ),
                          );
                        }

                        return Column(
                          children: [
                            // Action Row
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  TextButton.icon(
                                    onPressed: () async {
                                      try {
                                        await provider.markAllAsRead();
                                        if (context.mounted) {
                                          _showSnackBar(
                                            context,
                                            'Semua notifikasi ditandai telah dibaca',
                                            Icons.done_all_rounded,
                                            AppColors.success,
                                          );
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          _showSnackBar(
                                            context,
                                            'Gagal menandai dibaca: $e',
                                            Icons.error_outline_rounded,
                                            AppColors.error,
                                          );
                                        }
                                      }
                                    },
                                    icon: const Icon(Icons.done_all_rounded, size: 16, color: AppColors.primary),
                                    label: const Text(
                                      'Tandai Dibaca Semua',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () async {
                                      final confirmed = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => Dialog(
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                          backgroundColor: Colors.white,
                                          child: Padding(
                                            padding: const EdgeInsets.all(24.0),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.all(16),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.error.withValues(alpha: 0.1),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.delete_sweep_rounded,
                                                    color: AppColors.error,
                                                    size: 40,
                                                  ),
                                                ),
                                                const SizedBox(height: 20),
                                                Text(
                                                  'Hapus Semua Notifikasi',
                                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 18,
                                                      ),
                                                ),
                                                const SizedBox(height: 12),
                                                Text(
                                                  'Apakah Anda yakin ingin menghapus semua notifikasi Anda?',
                                                  textAlign: TextAlign.center,
                                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                        color: AppColors.textSecondary,
                                                      ),
                                                ),
                                                const SizedBox(height: 24),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: TextButton(
                                                        onPressed: () => Navigator.pop(ctx, false),
                                                        style: TextButton.styleFrom(
                                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius.circular(12),
                                                          ),
                                                        ),
                                                        child: const Text(
                                                          'Batal',
                                                          style: TextStyle(
                                                            color: AppColors.textSecondary,
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Expanded(
                                                      child: ElevatedButton(
                                                        onPressed: () => Navigator.pop(ctx, true),
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor: AppColors.error,
                                                          foregroundColor: Colors.white,
                                                          elevation: 0,
                                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius.circular(12),
                                                          ),
                                                        ),
                                                        child: const Text(
                                                          'Hapus',
                                                          style: TextStyle(
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                      if (confirmed == true) {
                                        try {
                                          await provider.deleteAllNotifications();
                                          if (context.mounted) {
                                            _showSnackBar(
                                              context,
                                              'Semua notifikasi berhasil dihapus',
                                              Icons.delete_outline_rounded,
                                              AppColors.success,
                                            );
                                          }
                                        } catch (e) {
                                          if (context.mounted) {
                                            _showSnackBar(
                                              context,
                                              'Gagal menghapus notifikasi: $e',
                                              Icons.error_outline_rounded,
                                              AppColors.error,
                                            );
                                          }
                                        }
                                      }
                                    },
                                    icon: const Icon(Icons.delete_sweep_rounded, size: 16, color: Colors.red),
                                    label: const Text(
                                      'Hapus Semua',
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: ListView.separated(
                                padding: const EdgeInsets.fromLTRB(25, 0, 25, 25),
                                itemCount: notifications.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 15),
                                itemBuilder: (context, index) {
                                  final notif = notifications[index];
                                  final isRead = notif['is_read'] ?? false;

                                  return Dismissible(
                                    key: Key(notif['id']),
                                    direction: DismissDirection.endToStart,
                                    background: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsets.only(right: 20),
                                      child: const Icon(Icons.delete_rounded,
                                          color: Colors.white),
                                    ),
                                    onDismissed: (_) async {
                                      try {
                                        await provider.deleteNotification(notif['id']);
                                        if (context.mounted) {
                                          _showSnackBar(
                                            context,
                                            'Notifikasi dihapus',
                                            Icons.delete_outline_rounded,
                                            AppColors.textSecondary,
                                          );
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          _showSnackBar(
                                            context,
                                            'Gagal menghapus notifikasi: $e',
                                            Icons.error_outline_rounded,
                                            AppColors.error,
                                          );
                                        }
                                      }
                                    },
                                    child: GestureDetector(
                                      onTap: () async {
                                        try {
                                          await provider.markAsRead(notif['id']);
                                          if (context.mounted) {
                                            _showSnackBar(
                                              context,
                                              'Notifikasi ditandai dibaca',
                                              Icons.check_circle_outline_rounded,
                                              AppColors.success,
                                            );
                                          }
                                        } catch (e) {
                                          // ignore
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(20),
                                        decoration: BoxDecoration(
                                          color: isRead
                                              ? Colors.white.withValues(alpha: 0.6)
                                              : Colors.white,
                                          borderRadius: BorderRadius.circular(20),
                                          boxShadow: [
                                            BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.03),
                                                blurRadius: 10,
                                                offset: const Offset(0, 5)),
                                          ],
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: isRead
                                                    ? AppColors.textTertiary
                                                        .withValues(alpha: 0.1)
                                                    : AppColors.primary
                                                        .withValues(alpha: 0.1),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                  Icons.notifications_active_rounded,
                                                  color: isRead
                                                      ? AppColors.textTertiary
                                                      : AppColors.primary,
                                                  size: 20),
                                            ),
                                            const SizedBox(width: 15),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(notif['title'] ?? 'Judul',
                                                      style: TextStyle(
                                                          fontWeight: isRead
                                                              ? FontWeight.normal
                                                              : FontWeight.bold,
                                                          color: isRead
                                                              ? AppColors
                                                                  .textSecondary
                                                                : AppColors
                                                                    .textPrimary)),
                                                  const SizedBox(height: 5),
                                                  Text(
                                                      notif['message'] ??
                                                          'Pesan notifikasi.',
                                                      style: const TextStyle(
                                                          fontSize: 12,
                                                          color: AppColors
                                                              .textSecondary)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
