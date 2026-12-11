import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const Color primary = Color(0xFF586B35);
  static const Color secondary = Color(0xFF879B57);
  static const Color accent = Color(0xFFD4A45B);
  static const Color deepOlive = Color(0xFF344225);
  static const Color paper = Color(0xFFFBFAF5);
  static const double contentMaxWidth = 480;
  static const double pagePadding = 24;
  static const double cardRadius = 20;
  static const double controlRadius = 14;
  static const double authHeroTitleSize = 29;
  static const double authCenteredTitleSize = 26;
  static const double authInputSize = 14;
  static const double authCaptionSize = 12;
  static const double authButtonHeight = 48;
  static const double authFieldHeight = 42;
  static const double authCardPadding = 16;
  static const double authSpacing = 10;
  static const double promoMobileAspectRatio = 1.5;
  static const double promoWideAspectRatio = 1.85;
  static const double promoMaxWidth = 900;
  static const double promoMaxHeight = 420;
  static const double productCardAspectRatio = 0.72;
  static const double productCarouselHeightFactor = 0.76;
  static const double productGridMaxWidth = 230;
  static const double storePagePadding = 18;
  static const double storeSectionGap = 20;
  static const double storeGridGap = 8;
  static const double storeContentMaxWidth = 1120;
  static const double storeWideBreakpoint = 700;
  static const double productCarouselCardFraction = 0.48;
  static const double productCarouselMaxHeight = 360;
  static const double productDetailImageAspectRatio = 1.18;
  static const double productTitleFontSize = 18;
  static const double productPriceFontSize = 20;
  static const double storeSearchRadius = 32;

  static double responsiveTypographyScale(BuildContext context) =>
      (MediaQuery.sizeOf(context).width / 390).clamp(0.88, 1.08).toDouble();

  static double responsiveFontSize(BuildContext context, double baseSize) {
    return baseSize * responsiveTypographyScale(context);
  }

  static double responsiveExtent(BuildContext context, double baseExtent) {
    final width = MediaQuery.sizeOf(context).width;
    return (baseExtent * (width / 390).clamp(0.9, 1.08)).toDouble();
  }

  static ThemeData responsiveTypography(BuildContext context, ThemeData theme) {
    final scale = responsiveTypographyScale(context);
    final appBarTitleStyle = theme.appBarTheme.titleTextStyle;
    return theme.copyWith(
      textTheme: theme.textTheme.apply(fontSizeFactor: scale),
      primaryTextTheme: theme.primaryTextTheme.apply(fontSizeFactor: scale),
      appBarTheme: theme.appBarTheme.copyWith(
        titleTextStyle:
            appBarTitleStyle == null || appBarTitleStyle.fontSize == null
            ? appBarTitleStyle
            : appBarTitleStyle.copyWith(
                fontSize: appBarTitleStyle.fontSize! * scale,
              ),
      ),
    );
  }

  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: primary,
          secondary: secondary,
          tertiary: accent,
          primaryContainer: const Color(0xFFE6EBCF),
          onPrimaryContainer: const Color(0xFF29351D),
          secondaryContainer: const Color(0xFFE9EDDC),
          onSecondaryContainer: const Color(0xFF303A22),
          surface: paper,
        );
    return _build(scheme);
  }

  static ThemeData get dark {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFFBDD295),
          onPrimary: const Color(0xFF20291A),
          primaryContainer: const Color(0xFF35472D),
          onPrimaryContainer: const Color(0xFFE4EED6),
          secondary: const Color(0xFFAFC28A),
          onSecondary: const Color(0xFF27311F),
          secondaryContainer: const Color(0xFF29382B),
          onSecondaryContainer: const Color(0xFFE1E9D8),
          tertiary: const Color(0xFFE4BA78),
          onTertiary: const Color(0xFF302511),
          surface: const Color(0xFF121812),
          onSurface: const Color(0xFFE9EEE4),
          onSurfaceVariant: const Color(0xFFBAC5B4),
          outline: const Color(0xFF899681),
          outlineVariant: const Color(0xFF424E43),
        );
    return _build(scheme);
  }

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
    );
    final outline = scheme.outlineVariant;
    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
        ),
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 2,
        shadowColor: scheme.shadow.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: outline.withValues(alpha: 0.55)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.42),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: outline.withValues(alpha: 0.7)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
        iconColor: scheme.primary,
        prefixIconColor: scheme.primary,
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: scheme.error, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
          overlayColor: scheme.onPrimary.withValues(alpha: 0.12),
          minimumSize: const Size.fromHeight(54),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(controlRadius),
          ),
          textStyle: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary, width: 1.2),
          overlayColor: scheme.primary.withValues(alpha: 0.08),
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(controlRadius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          overlayColor: scheme.primary.withValues(alpha: 0.08),
          textStyle: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.secondary.withValues(alpha: 0.25),
        selectionHandleColor: scheme.primary,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
        elevation: 8,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => base.textTheme.labelSmall?.copyWith(
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
