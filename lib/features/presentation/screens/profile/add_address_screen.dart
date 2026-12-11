import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../data/models/shop_models.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controllers = List.generate(6, (_) => TextEditingController());

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Add New Address'),
      leading: IconButton(
        tooltip: 'Back',
        onPressed: () => context.pop(),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
    ),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = AppTheme.responsiveExtent(
            context,
            constraints.maxWidth < 380 ? 16 : AppTheme.storePagePadding,
          );
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.contentMaxWidth,
              ),
              child: Form(
                key: _formKey,
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    AppTheme.responsiveExtent(context, 16),
                    horizontalPadding,
                    AppTheme.responsiveExtent(context, 28),
                  ),
                  children: [
                    Text(
                      'Where should we deliver your order?',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    SizedBox(height: AppTheme.responsiveExtent(context, 20)),
                    _field(
                      context,
                      index: 0,
                      label: 'Full Name',
                      hint: 'Enter your full name',
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                    ),
                    _field(
                      context,
                      index: 1,
                      label: 'Phone Number',
                      hint: '10-digit mobile number',
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: _validatePhone,
                    ),
                    _field(
                      context,
                      index: 2,
                      label: 'Address Line',
                      hint: 'House number, street, area',
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                    ),
                    _field(
                      context,
                      index: 3,
                      label: 'City',
                      hint: 'Enter your city',
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                    ),
                    _field(
                      context,
                      index: 4,
                      label: 'State',
                      hint: 'Enter your state',
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                    ),
                    _field(
                      context,
                      index: 5,
                      label: 'Postal Code / PIN Code',
                      hint: '6-digit PIN code',
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      validator: _validatePostalCode,
                      onFieldSubmitted: (_) => _save(),
                    ),
                    SizedBox(height: AppTheme.responsiveExtent(context, 10)),
                    FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Save Address'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _field(
    BuildContext context, {
    required int index,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextInputAction textInputAction = TextInputAction.next,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    void Function(String)? onFieldSubmitted,
  }) => Padding(
    padding: EdgeInsets.only(bottom: AppTheme.responsiveExtent(context, 14)),
    child: TextFormField(
      controller: _controllers[index],
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(labelText: label, hintText: hint),
      validator: validator ?? _validateRequired,
    ),
  );

  String? _validateRequired(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  String? _validatePhone(String? value) {
    final requiredError = _validateRequired(value);
    if (requiredError != null) return requiredError;
    return RegExp(r'^\d{10}$').hasMatch(value!.trim())
        ? null
        : 'Enter a valid 10-digit phone number.';
  }

  String? _validatePostalCode(String? value) {
    final requiredError = _validateRequired(value);
    if (requiredError != null) return requiredError;
    return RegExp(r'^[1-9]\d{5}$').hasMatch(value!.trim())
        ? null
        : 'Enter a valid 6-digit Indian PIN code.';
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.pop(
      AddressInput(
        label: 'Home',
        name: _controllers[0].text.trim(),
        phone: _controllers[1].text.trim(),
        line1: _controllers[2].text.trim(),
        city: _controllers[3].text.trim(),
        state: _controllers[4].text.trim(),
        postalCode: _controllers[5].text.trim(),
      ),
    );
  }
}
