import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class AuthFlowFooter extends StatelessWidget {
  const AuthFlowFooter({
    super.key,
    required this.prompt,
    required this.actionLabel,
    required this.onPressed,
    this.actionIcon = Icons.arrow_forward_rounded,
    this.prominent = false,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onPressed;
  final IconData actionIcon;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (prominent) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
        builder: (context, progress, child) => Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(
              0,
              AppTheme.responsiveExtent(context, 8) * (1 - progress),
            ),
            child: child,
          ),
        ),
        child: Column(
          children: [
            Text(
              prompt,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurface,
                fontSize: AppTheme.responsiveFontSize(
                  context,
                  AppTheme.authCaptionSize,
                ),
              ),
            ),
            SizedBox(height: AppTheme.responsiveExtent(context, 8)),
            _AuthFooterButton(
              label: actionLabel,
              icon: actionIcon,
              onPressed: onPressed,
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final promptText = Text(
          prompt,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colors.onSurface,
            fontSize: AppTheme.responsiveFontSize(
              context,
              AppTheme.authCaptionSize,
            ),
          ),
        );
        return Column(
          children: [
            if (constraints.maxWidth < AppTheme.responsiveExtent(context, 360))
              Center(child: promptText)
            else
              Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: colors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  Flexible(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppTheme.responsiveExtent(context, 10),
                      ),
                      child: promptText,
                    ),
                  ),
                  Expanded(
                    child: Divider(
                      color: colors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                ],
              ),
            TextButton.icon(
              onPressed: onPressed,
              style: TextButton.styleFrom(
                foregroundColor: colors.primary,
                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: AppTheme.responsiveFontSize(context, 14),
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: Icon(
                actionIcon,
                size: AppTheme.responsiveExtent(context, 17),
              ),
              label: Text(actionLabel),
            ),
          ],
        );
      },
    );
  }
}

class _AuthFooterButton extends StatefulWidget {
  const _AuthFooterButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  State<_AuthFooterButton> createState() => _AuthFooterButtonState();
}

class _AuthFooterButtonState extends State<_AuthFooterButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOut,
        child: Material(
          color: colors.surface,
          shape: StadiumBorder(
            side: BorderSide(color: colors.primary, width: 1),
          ),
          child: InkWell(
            onTap: widget.onPressed,
            onHighlightChanged: (highlighted) {
              setState(() => _pressed = highlighted);
            },
            customBorder: const StadiumBorder(),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppTheme.responsiveExtent(context, 16),
                vertical: AppTheme.responsiveExtent(context, 9),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.label,
                      softWrap: false,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                        fontSize: AppTheme.responsiveFontSize(context, 14),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: AppTheme.responsiveExtent(context, 8)),
                    Icon(
                      widget.icon,
                      color: colors.primary,
                      size: AppTheme.responsiveExtent(context, 19),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
