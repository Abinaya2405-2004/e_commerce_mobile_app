import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class OliveGradientButton extends StatelessWidget {
  const OliveGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final controlRadius = AppTheme.responsiveExtent(
      context,
      AppTheme.controlRadius,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [AppTheme.primary, AppTheme.secondary],
        ),
        borderRadius: BorderRadius.circular(controlRadius),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: colors.onPrimary,
          disabledBackgroundColor: Colors.transparent,
          disabledForegroundColor: colors.onPrimary,
          shadowColor: Colors.transparent,
          minimumSize: Size.fromHeight(
            AppTheme.responsiveExtent(context, AppTheme.authButtonHeight),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: AppTheme.responsiveExtent(context, 12),
            vertical: AppTheme.responsiveExtent(context, 10),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(controlRadius),
          ),
          overlayColor: colors.onPrimary.withValues(alpha: 0.14),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: isLoading
              ? SizedBox(
                  key: const ValueKey('loading'),
                  width: AppTheme.responsiveExtent(context, 20),
                  height: AppTheme.responsiveExtent(context, 20),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.onPrimary,
                  ),
                )
              : Row(
                  key: const ValueKey('label'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: AppTheme.responsiveExtent(context, 10)),
                    Container(
                      width: AppTheme.responsiveExtent(context, 26),
                      height: AppTheme.responsiveExtent(context, 26),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: AppTheme.responsiveExtent(context, 17),
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
