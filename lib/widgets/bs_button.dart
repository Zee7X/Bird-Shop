// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

enum BSButtonVariant { primary, secondary, ghost, destructive }

enum BSButtonSize { sm, md, lg }

class BSButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final BSButtonVariant variant;
  final BSButtonSize size;
  final bool isLoading;

  const BSButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = BSButtonVariant.primary,
    this.size = BSButtonSize.md,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = onPressed != null && !isLoading;

    final height = switch (size) {
      BSButtonSize.sm => 36.0,
      BSButtonSize.md => 44.0,
      BSButtonSize.lg => 52.0,
    };

    final fontSize = switch (size) {
      BSButtonSize.sm => 13.0,
      BSButtonSize.md => 14.0,
      BSButtonSize.lg => 16.0,
    };

    final backgroundColor = switch (variant) {
      BSButtonVariant.primary => AppColors.primary,
      BSButtonVariant.secondary => Colors.transparent,
      BSButtonVariant.ghost => Colors.transparent,
      BSButtonVariant.destructive => AppColors.error,
    };

    final foregroundColor = switch (variant) {
      BSButtonVariant.primary => AppColors.textInverse,
      BSButtonVariant.secondary => AppColors.primary,
      BSButtonVariant.ghost => AppColors.textSecondary,
      BSButtonVariant.destructive => AppColors.textInverse,
    };

    final borderSide = switch (variant) {
      BSButtonVariant.secondary =>
        const BorderSide(color: AppColors.primary, width: 1.5),
      _ => BorderSide.none,
    };

    return SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          disabledBackgroundColor: backgroundColor.withOpacity(0.4),
          disabledForegroundColor: foregroundColor.withOpacity(0.4),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.pill,
            side: borderSide,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
        child: isLoading
            ? SizedBox(
                width: fontSize,
                height: fontSize,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
                ),
              )
            : Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
