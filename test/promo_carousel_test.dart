import 'package:e_commerce/core/theme/app_theme.dart';
import 'package:e_commerce/features/presentation/widgets/flash_widget/flash_sale_banner.dart';
import 'package:e_commerce/features/presentation/widgets/promo_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('flash sale showcase fits mobile widths and counts down', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    try {
      for (final width in [320.0, 390.0, 430.0]) {
        tester.view.physicalSize = Size(width, 760);
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(width: width, child: const FlashSaleBanner()),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Shop the sale'), findsOneWidget);
        expect(find.byType(PageView), findsNothing);
        expect(find.byType(Image), findsNothing);
        expect(
          tester.getSize(find.byType(AspectRatio).first).height,
          lessThan(260),
        );
        expect(find.text('DAYS'), findsOneWidget);
        expect(find.text('HOURS'), findsOneWidget);
        expect(find.text('MINUTES'), findsOneWidget);
        expect(find.text('SECONDS'), findsOneWidget);
        expect(find.text('30'), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(milliseconds: 450));
        expect(find.text('29'), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        expect(find.bySemanticsLabel('FLASH SALE!'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('previous promotional slides remain swipeable', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(390, 760);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: PromoCarousel()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('THE EVERYDAY\nEDIT'), findsOneWidget);
    final controller = tester
        .widget<PageView>(find.byType(PageView))
        .controller!;
    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();

    expect(controller.page, closeTo(1, 0.01));
    expect(find.text('CURATED\nSTYLE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('promotion carousel uses readable colors in dark mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: const Scaffold(body: PromoCarousel()),
      ),
    );

    final title = tester.widget<Text>(find.text('THE EVERYDAY\nEDIT'));
    final exploreButton = tester
        .widgetList<TextButton>(find.byType(TextButton))
        .first;
    final card = tester
        .widgetList<Material>(find.byType(Material))
        .firstWhere(
          (material) =>
              material.color == AppTheme.dark.colorScheme.surfaceContainerLow,
        );

    expect(title.style?.color, AppTheme.dark.colorScheme.onSurface);
    expect(
      exploreButton.style?.backgroundColor?.resolve({}),
      AppTheme.dark.colorScheme.primary,
    );
    expect(card.color, AppTheme.dark.colorScheme.surfaceContainerLow);
    expect(tester.takeException(), isNull);
  });
}
