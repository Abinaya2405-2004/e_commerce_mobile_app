import 'package:flutter/material.dart';
import 'package:e_commerce/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the olive palette for primary and sign-in buttons', () {
    final theme = AppTheme.light;

    expect(theme.colorScheme.primary, AppTheme.primary);
    expect(
      theme.filledButtonTheme.style?.backgroundColor?.resolve({}),
      AppTheme.primary,
    );
    expect(
      theme.textButtonTheme.style?.foregroundColor?.resolve({}),
      AppTheme.primary,
    );
  });

  testWidgets('auth font and control sizes respond to viewport width', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    var fontSize = 0.0;
    var controlSize = 0.0;

    Future<void> readSizes(Size viewport) async {
      tester.view.physicalSize = viewport;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              fontSize = AppTheme.responsiveFontSize(
                context,
                AppTheme.authInputSize,
              );
              controlSize = AppTheme.responsiveExtent(
                context,
                AppTheme.authButtonHeight,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    }

    await readSizes(const Size(320, 640));
    final mobileFontSize = fontSize;
    final mobileControlSize = controlSize;
    await readSizes(const Size(900, 720));

    expect(fontSize, greaterThan(mobileFontSize));
    expect(controlSize, greaterThan(mobileControlSize));
  });

  testWidgets('global theme typography responds to viewport width', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    var titleSize = 0.0;

    Future<void> readTitleSize(Size viewport) async {
      tester.view.physicalSize = viewport;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => Theme(
            data: AppTheme.responsiveTypography(context, Theme.of(context)),
            child: child ?? const SizedBox.shrink(),
          ),
          home: Builder(
            builder: (context) {
              titleSize = Theme.of(context).textTheme.titleLarge!.fontSize!;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    }

    await readTitleSize(const Size(320, 640));
    final mobileTitleSize = titleSize;
    await readTitleSize(const Size(900, 720));

    expect(titleSize, greaterThan(mobileTitleSize));
  });
}
