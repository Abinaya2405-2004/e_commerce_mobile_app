import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import 'auth_background.dart';

export 'auth_flow_footer.dart';

class AuthFlowLayout extends StatelessWidget {
  const AuthFlowLayout({
    super.key,
    required this.header,
    required this.form,
    required this.footer,
  });

  final Widget header;
  final Widget form;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: isDark
            ? theme.colorScheme.surface
            : AppTheme.deepOlive,
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final sidePadding = AppTheme.responsiveExtent(
                context,
                constraints.maxWidth < 380 ? 16 : 24,
              );
              return SingleChildScrollView(
                padding: EdgeInsets.only(
                  top: MediaQuery.paddingOf(context).top,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: CustomPaint(
                    painter: AuthBackgroundPainter(
                      backgroundColor: isDark
                          ? theme.colorScheme.surface
                          : AppTheme.paper,
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        sidePadding,
                        AppTheme.responsiveExtent(context, 8),
                        sidePadding,
                        AppTheme.responsiveExtent(context, 20),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppTheme.contentMaxWidth,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              header,
                              SizedBox(
                                height: AppTheme.responsiveExtent(context, 16),
                              ),
                              form,
                              SizedBox(
                                height: AppTheme.responsiveExtent(context, 14),
                              ),
                              footer,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class AuthHeroHeader extends StatelessWidget {
  const AuthHeroHeader({
    super.key,
    required this.title,
    required this.accentTitle,
    required this.subtitle,
    required this.icon,
    this.leading,
    this.action,
    this.centered = false,
    this.accentOnNewLine = false,
    this.showAddBadge = false,
  });

  final String title;
  final String accentTitle;
  final String subtitle;
  final IconData icon;
  final Widget? leading;
  final Widget? action;
  final bool centered;
  final bool accentOnNewLine;
  final bool showAddBadge;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (leading != null || action != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              leading ?? const SizedBox.shrink(),
              action ?? const SizedBox.shrink(),
            ],
          ),
          SizedBox(height: AppTheme.responsiveExtent(context, 8)),
        ],
        if (centered)
          Column(
            children: [
              _badge(context),
              SizedBox(height: AppTheme.responsiveExtent(context, 10)),
              _title(context, textAlign: TextAlign.center),
              SizedBox(height: AppTheme.responsiveExtent(context, 3)),
              _subtitle(context, textAlign: TextAlign.center),
            ],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _title(context),
                    SizedBox(height: AppTheme.responsiveExtent(context, 5)),
                    _subtitle(context),
                  ],
                ),
              ),
              SizedBox(width: AppTheme.responsiveExtent(context, 10)),
              _badge(context),
            ],
          ),
        SizedBox(height: AppTheme.responsiveExtent(context, 8)),
        Container(
          width: AppTheme.responsiveExtent(context, 42),
          height: AppTheme.responsiveExtent(context, 2),
          decoration: BoxDecoration(
            color: AppTheme.accent,
            borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          ),
        ),
      ],
    );
  }

  Widget _title(BuildContext context, {TextAlign? textAlign}) {
    final style = Theme.of(context).textTheme.headlineSmall?.copyWith(
      color: Colors.white,
      fontSize: AppTheme.responsiveFontSize(
        context,
        centered ? AppTheme.authCenteredTitleSize : AppTheme.authHeroTitleSize,
      ),
      height: 1.06,
      fontWeight: FontWeight.w800,
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: centered ? Alignment.center : Alignment.centerLeft,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: title, style: style),
            if (accentOnNewLine) const TextSpan(text: '\n'),
            TextSpan(
              text: accentTitle,
              style: style?.copyWith(color: AppTheme.accent),
            ),
          ],
        ),
        textAlign: textAlign,
      ),
    );
  }

  Widget _subtitle(BuildContext context, {TextAlign? textAlign}) {
    return Text(
      subtitle,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Colors.white.withValues(alpha: 0.86),
        height: 1.35,
      ),
      textAlign: textAlign,
    );
  }

  Widget _badge(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final badgeSize = AppTheme.responsiveExtent(context, 88);
    return SizedBox(
      width: badgeSize,
      height: badgeSize,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: AppTheme.responsiveExtent(context, 82),
            height: AppTheme.responsiveExtent(context, 82),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.62),
                width: AppTheme.responsiveExtent(context, 2),
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.secondary, AppTheme.primary],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: AppTheme.responsiveExtent(context, 16),
                  offset: Offset(0, AppTheme.responsiveExtent(context, 6)),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: AppTheme.responsiveExtent(context, 40),
            ),
          ),
          if (showAddBadge)
            Positioned(
              right: -AppTheme.responsiveExtent(context, 2),
              bottom: 0,
              child: Container(
                width: AppTheme.responsiveExtent(context, 30),
                height: AppTheme.responsiveExtent(context, 30),
                decoration: BoxDecoration(
                  color: AppTheme.accent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: AppTheme.responsiveExtent(context, 2),
                  ),
                ),
                child: Icon(
                  Icons.add_rounded,
                  color: AppTheme.deepOlive,
                  size: AppTheme.responsiveExtent(context, 21),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
