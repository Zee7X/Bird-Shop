// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/bs_card.dart';

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  String _searchQuery = '';
  final _searchController = TextEditingController();

  final List<Map<String, String>> _faqs = [
    {
      'question': 'Bagaimana cara melakukan pembayaran?',
      'answer':
          'Setelah melakukan checkout pesanan, Anda dapat mentransfer pembayaran ke rekening BCA kami yang tertera di halaman pembayaran. Setelah transfer, pastikan Anda mengunggah foto bukti pembayaran pada menu "Pesanan Saya" -> "Upload Bukti Pembayaran" agar pesanan dapat segera diverifikasi oleh admin.'
    },
    {
      'question': 'Berapa lama proses verifikasi pembayaran?',
      'answer':
          'Admin kami akan memverifikasi bukti pembayaran Anda dalam waktu maksimal 1x24 jam setelah diunggah. Status pesanan Anda akan berubah menjadi "Diproses" setelah pembayaran berhasil diverifikasi.'
    },
    {
      'question': 'Bagaimana cara membatalkan pesanan?',
      'answer':
          'Anda dapat membatalkan pesanan secara langsung sebelum melakukan pembayaran (saat status masih "Menunggu Pembayaran"). Masuk ke menu "Pesanan Saya" -> pilih pesanan Anda -> lalu tekan tombol "Batalkan Pesanan".'
    },
    {
      'question': 'Apakah burung dikirim dalam kondisi aman?',
      'answer':
          'Ya! Kami menggunakan kurir khusus pengiriman hewan dengan kotak pengiriman berlubang udara yang aman dan nyaman bagi burung. Sebelum dikirim, burung dipastikan dalam kondisi sehat, lincah, dan sudah diberi makan.'
    },
    {
      'question': 'Bagaimana jika burung yang diterima mati/sakit?',
      'answer':
          'Kami memberikan garansi kematian/sakit saat tiba (Death on Arrival). Untuk mengklaim garansi, Anda wajib merekam video unboxing dari saat paket kotak pengiriman masih tersegel hingga dibuka tanpa jeda/editing, lalu hubungi customer support kami dalam waktu maksimal 2 jam setelah paket diterima.'
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, IconData icon, Color color) {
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

    final filteredFaqs = _faqs.where((faq) {
      final q = faq['question']!.toLowerCase();
      final a = faq['answer']!.toLowerCase();
      final query = _searchQuery.toLowerCase();
      return q.contains(query) || a.contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Centered Custom App Bar
            Padding(
              padding: EdgeInsets.fromLTRB(
                size.width * 0.065,
                size.height * 0.02,
                size.width * 0.065,
                size.height * 0.015,
              ),
              child: Stack(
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
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          size: 22,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'Pusat Bantuan',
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24.0, vertical: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Premium Search Bar (Matching Home Styling)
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
                          const Icon(Icons.search,
                              size: 20, color: AppColors.textTertiary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (value) =>
                                  setState(() => _searchQuery = value),
                              style: const TextStyle(
                                  fontSize: 13, color: AppColors.textPrimary),
                              decoration: const InputDecoration(
                                hintText: 'Cari pertanyaan Anda...',
                                hintStyle: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                          if (_searchQuery.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              child: const Icon(Icons.clear_rounded,
                                  size: 18, color: AppColors.textTertiary),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),

                    Text(
                      'Pertanyaan Populer',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                    ),
                    const SizedBox(height: 12),

                    if (filteredFaqs.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Column(
                          children: [
                            Icon(Icons.help_outline_rounded,
                                size: 48, color: AppColors.textTertiary),
                            SizedBox(height: 12),
                            Text(
                              'Pertanyaan tidak ditemukan',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: AppColors.textSecondary, fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    else
                      ...filteredFaqs.map((faq) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Theme(
                            data: Theme.of(context)
                                .copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              title: Text(
                                faq['question']!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              iconColor: AppColors.primary,
                              collapsedIconColor: AppColors.textSecondary,
                              childrenPadding:
                                  const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              children: [
                                Text(
                                  faq['answer']!,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                    const SizedBox(height: 30),

                    // Hubungi Kami Section
                    Text(
                      'Masih butuh bantuan?',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                    ),
                    const SizedBox(height: 12),

                    BSCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Hubungi Customer Support kami melalui kanal di bawah ini:',
                            style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                                height: 1.4),
                          ),
                          const SizedBox(height: 16),
                          _buildContactItem(
                            icon: Icons.chat_rounded,
                            title: 'WhatsApp Chat',
                            subtitle: '+62 812-3456-7890',
                            color: Colors.green,
                            onTap: () {
                              Clipboard.setData(
                                  const ClipboardData(text: '+6281234567890'));
                              _showSnackBar(
                                'Nomor WhatsApp disalin ke clipboard',
                                Icons.check_circle_outline_rounded,
                                AppColors.success,
                              );
                            },
                          ),
                          const Divider(height: 24, color: Color(0xFFE2E8F0)),
                          _buildContactItem(
                            icon: Icons.mail_outline_rounded,
                            title: 'Email Support',
                            subtitle: 'support@birdshop.com',
                            color: AppColors.primary,
                            onTap: () {
                              Clipboard.setData(const ClipboardData(
                                  text: 'support@birdshop.com'));
                              _showSnackBar(
                                'Email disalin ke clipboard',
                                Icons.check_circle_outline_rounded,
                                AppColors.success,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.copy_rounded,
                size: 16, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
