import 'package:e_commerce/core/theme/app_theme.dart';
import 'package:e_commerce/features/presentation/widgets/promo_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('promotions swipe and fit common mobile widths', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final width in [320.0, 390.0, 430.0]) {
      tester.view.physicalSize = Size(width, 760);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(width: width, child: const PromoCarousel()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final controller = tester.widget<PageView>(find.byType(PageView));
      final startPage = controller.controller!.page!.round();
      expect(tester.takeException(), isNull);

      final forward = startPage < 2;
      await tester.drag(
        find.byType(PageView),
        Offset(forward ? -width * 0.8 : width * 0.8, 0),
      );
      await tester.pumpAndSettle();

      expect(
        controller.controller!.page,
        closeTo(startPage + (forward ? 1 : -1), 0.01),
      );
      expect(tester.takeException(), isNull);
    }
  });
}
