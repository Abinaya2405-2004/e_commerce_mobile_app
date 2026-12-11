import 'package:e_commerce/core/theme/app_theme.dart';
import 'package:e_commerce/features/data/models/shop_models.dart';
import 'package:e_commerce/features/presentation/screens/profile/add_address_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('validates required fields and returns a valid address', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;

    final router = GoRouter(
      initialLocation: '/addresses',
      routes: [
        GoRoute(path: '/addresses', builder: (_, _) => _AddressListHome()),
        GoRoute(
          path: '/addresses/add',
          builder: (_, _) => const AddAddressScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.tap(find.text('Open Add Address'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    final phoneInput = find.descendant(
      of: fields.at(1),
      matching: find.byType(TextField),
    );
    final postalInput = find.descendant(
      of: fields.at(5),
      matching: find.byType(TextField),
    );
    expect(
      tester.widget<TextField>(phoneInput).keyboardType,
      TextInputType.number,
    );
    expect(
      tester.widget<TextField>(postalInput).keyboardType,
      TextInputType.number,
    );

    await tester.tap(find.text('Save Address'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required.'), findsWidgets);

    await tester.enterText(fields.at(0), '   ');
    await tester.enterText(fields.at(1), '123456789');
    await tester.enterText(fields.at(2), '11 Olive Street');
    await tester.enterText(fields.at(3), 'Pune');
    await tester.enterText(fields.at(4), 'Maharashtra');
    await tester.enterText(fields.at(5), '56001');
    await tester.tap(find.text('Save Address'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid 10-digit phone number.'), findsOneWidget);
    expect(find.text('Enter a valid 6-digit Indian PIN code.'), findsOneWidget);
    expect(find.text('Open Add Address'), findsNothing);

    await tester.enterText(fields.at(0), 'Asha Patel');
    await tester.enterText(fields.at(1), '9876543210');
    await tester.enterText(fields.at(5), '560001');
    await tester.tap(find.text('Save Address'));
    await tester.pumpAndSettle();

    expect(
      find.text('Asha Patel|11 Olive Street|Pune|Maharashtra|560001'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

class _AddressListHome extends StatefulWidget {
  const _AddressListHome();

  @override
  State<_AddressListHome> createState() => _AddressListHomeState();
}

class _AddressListHomeState extends State<_AddressListHome> {
  AddressInput? _address;

  Future<void> _openAddressForm() async {
    final address = await context.push<AddressInput>('/addresses/add');
    if (!mounted || address == null) return;
    setState(() => _address = address);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(
            onPressed: _openAddressForm,
            child: const Text('Open Add Address'),
          ),
          if (_address case final address?)
            Text(
              '${address.name}|${address.line1}|${address.city}|'
              '${address.state}|${address.postalCode}',
            ),
        ],
      ),
    ),
  );
}
