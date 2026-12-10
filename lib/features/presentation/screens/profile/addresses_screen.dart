// ignore_for_file: unnecessary_underscores
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../data/models/shop_models.dart';
import '../../blocs/shop/shop_bloc.dart';
import '../../blocs/shop/shop_event.dart';
import '../../blocs/shop/shop_state.dart';
import '../../widgets/store_empty_state.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;
    context.read<ShopBloc>().add(const AddressesRequested());
  }

  Future<void> _addAddress() async {
    final input = await showDialog<AddressInput>(
      context: context,
      builder: (_) => const _AddressDialog(),
    );
    if (input == null || !mounted) return;
    context.read<ShopBloc>().add(AddressAdded(input));
  }

  Future<void> _editAddress(Address address) async {
    final updated = await showDialog<Address>(
      context: context,
      builder: (_) => _EditAddressDialog(address: address),
    );
    if (updated == null || !mounted) return;
    context.read<ShopBloc>().add(AddressUpdated(updated));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Saved addresses')),
    floatingActionButton: FloatingActionButton(
      onPressed: _addAddress,
      child: const Icon(Icons.add),
    ),
    body: BlocConsumer<ShopBloc, ShopState>(
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error!)));
        }
      },
      builder: (context, state) {
        if (state is ShopInitial ||
            state.isLoadingAddresses && state.addresses.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.addresses.isEmpty) {
          if (state.error != null) {
            return StoreEmptyState(
              icon: Icons.error_outline,
              title: 'Addresses unavailable',
              message: state.error!,
              actionLabel: 'Try again',
              onAction: () =>
                  context.read<ShopBloc>().add(const AddressesRequested()),
            );
          }
          return const StoreEmptyState(
            icon: Icons.location_on_outlined,
            title: 'No saved addresses',
            message: 'Add an address to make checkout quicker.',
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.storeContentMaxWidth,
            ),
            child: ListView.separated(
              padding: EdgeInsets.all(AppTheme.storePagePadding),
              itemCount: state.addresses.length,
              separatorBuilder: (_, _) =>
                  SizedBox(height: AppTheme.responsiveExtent(context, 8)),
              itemBuilder: (context, index) {
                final address = state.addresses[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.secondaryContainer,
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      child: const Icon(Icons.location_on_outlined),
                    ),
                    title: Text(address.label),
                    subtitle: Text(
                      '${address.name}\n${address.line1}, ${address.city} '
                      '${address.postalCode}\n${address.phone}',
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) {
                        if (action == 'delete') {
                          context.read<ShopBloc>().add(
                            AddressDeleted(address.id),
                          );
                        } else {
                          _editAddress(address);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    ),
  );
}

class _EditAddressDialog extends StatefulWidget {
  const _EditAddressDialog({required this.address});

  final Address address;

  @override
  State<_EditAddressDialog> createState() => _EditAddressDialogState();
}

class _EditAddressDialogState extends State<_EditAddressDialog> {
  late final List<TextEditingController> _controllers;
  final _form = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _controllers = [
      TextEditingController(text: widget.address.label),
      TextEditingController(text: widget.address.name),
      TextEditingController(text: widget.address.phone),
      TextEditingController(text: widget.address.line1),
      TextEditingController(text: widget.address.city),
      TextEditingController(text: widget.address.postalCode),
    ];
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _AddressFormDialog(
    title: 'Edit address',
    controllers: _controllers,
    form: _form,
    onSave: () => Address(
      id: widget.address.id,
      label: _controllers[0].text,
      name: _controllers[1].text,
      phone: _controllers[2].text,
      line1: _controllers[3].text,
      city: _controllers[4].text,
      postalCode: _controllers[5].text,
    ),
  );
}

class _AddressDialog extends StatefulWidget {
  const _AddressDialog();

  @override
  State<_AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<_AddressDialog> {
  final _form = GlobalKey<FormState>();
  final _controllers = List.generate(6, (_) => TextEditingController());

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _AddressFormDialog(
    title: 'Add address',
    controllers: _controllers,
    form: _form,
    onSave: () => AddressInput(
      label: _controllers[0].text,
      name: _controllers[1].text,
      phone: _controllers[2].text,
      line1: _controllers[3].text,
      city: _controllers[4].text,
      postalCode: _controllers[5].text,
    ),
  );
}

class _AddressFormDialog<T> extends StatelessWidget {
  const _AddressFormDialog({
    required this.title,
    required this.controllers,
    required this.form,
    required this.onSave,
  });

  final String title;
  final List<TextEditingController> controllers;
  final GlobalKey<FormState> form;
  final T Function() onSave;

  @override
  Widget build(BuildContext context) {
    const labels = [
      'Label',
      'Full name',
      'Phone',
      'Address',
      'City',
      'Postal code',
    ];
    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < controllers.length; index++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: AppTheme.responsiveExtent(context, 10),
                  ),
                  child: TextFormField(
                    controller: controllers[index],
                    decoration: InputDecoration(labelText: labels[index]),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Required'
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!form.currentState!.validate()) return;
            Navigator.pop(context, onSave());
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
