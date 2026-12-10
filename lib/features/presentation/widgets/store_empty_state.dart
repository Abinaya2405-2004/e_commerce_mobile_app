import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class StoreEmptyState extends StatelessWidget {
  const StoreEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badgeSize = AppTheme.responsiveExtent(context, 92);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppTheme.storePagePadding),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.contentMaxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: badgeSize,
                height: badgeSize,
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: badgeSize * 0.46,
                  color: theme.colorScheme.primary,
                ),
              ),
              SizedBox(height: AppTheme.responsiveExtent(context, 18)),
              Text(title, style: theme.textTheme.titleLarge),
              SizedBox(height: AppTheme.responsiveExtent(context, 6)),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                SizedBox(height: AppTheme.responsiveExtent(context, 18)),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
