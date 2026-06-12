import 'package:flutter/material.dart';

class BSChip extends StatelessWidget {
  final String status;
  final String? label;
  final bool showIcon;
  final double? fontSize;
  final EdgeInsetsGeometry? padding;

  const BSChip({
    super.key,
    required this.status,
    this.label,
    this.showIcon = false,
    this.fontSize,
    this.padding,
  });

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu Pembayaran';
      case 'pending_verification':
        return 'Menunggu Verifikasi';
      case 'confirmed':
        return 'Diproses';
      case 'shipped':
        return 'Dikirim';
      case 'rejected':
        return 'Dibatalkan';
      case 'completed':
        return 'Selesai';
      default:
        return status;
    }
  }

  IconData? _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.pending_outlined;
      case 'pending_verification':
        return Icons.access_time_filled_rounded;
      case 'confirmed':
        return Icons.check_circle_outline_rounded;
      case 'shipped':
        return Icons.local_shipping_outlined;
      case 'rejected':
        return Icons.cancel_outlined;
      case 'completed':
        return Icons.check_circle_rounded;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    switch (status.toLowerCase()) {
      case 'pending':
        bgColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        break;
      case 'pending_verification':
        bgColor = const Color(0xFFE0F2F1);
        textColor = const Color(0xFF00796B);
        break;
      case 'confirmed':
        bgColor = const Color(0xFFDBEAFE);
        textColor = const Color(0xFF1565C0);
        break;
      case 'shipped':
        bgColor = const Color(0xFFF3E5F5); // Light purple
        textColor = const Color(0xFF7B1FA2); // Deep purple
        break;
      case 'rejected':
        bgColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFFD32F2F);
        break;
      case 'completed':
        bgColor = const Color(0xFFE8F5E9); // Light green
        textColor = const Color(0xFF2E7D32); // Deep green
        break;
      default:
        bgColor = const Color(0xFFF1F5F9);
        textColor = const Color(0xFF475569);
    }

    final displayLabel = label ?? _getStatusLabel(status);
    final iconData = _getStatusIcon(status);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Container(
        key: ValueKey(status),
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (showIcon && iconData != null) ...[
              Icon(
                iconData,
                size: (fontSize ?? 12) - 1,
                color: textColor,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              displayLabel,
              style: TextStyle(
                color: textColor,
                fontSize: fontSize ?? 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
