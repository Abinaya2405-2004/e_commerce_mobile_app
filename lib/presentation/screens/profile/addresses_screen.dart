// ignore_for_file: unnecessary_underscores
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/shop_models.dart';
import '../../../data/repositories/shop_repository.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});
  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  late Future<List<Address>> future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    future = context.read<ShopRepository>().addresses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved addresses')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final repository = context.read<ShopRepository>();
          final input = await showDialog<AddressInput>(
            context: context,
            builder: (_) => const _AddressDialog(),
          );
          if (input == null) return;
          await repository.addAddress(input);
          if (!mounted) return;
          setState(() {
            future = repository.addresses();
          });
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Address>>(
        future: future,
        builder: (_, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final addresses = snapshot.data!;
          if (addresses.isEmpty) {
            return const Center(child: Text('No saved addresses'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: addresses.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, index) {
              final address = addresses[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(address.label),
                  subtitle: Text(
                    '${address.name}\n${address.line1}, ${address.city} ${address.postalCode}\n${address.phone}',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) async {
                      final repository = context.read<ShopRepository>();
                      if (action == 'delete') {
                        await repository.deleteAddress(address.id);
                      } else {
                        final updated = await showDialog<Address>(
                          context: context,
                          builder: (_) => _EditAddressDialog(address: address),
                        );
                        if (updated != null) {
                          await repository.updateAddress(updated);
                        }
                      }
                      if (!mounted) return;
                      setState(() {
                        future = repository.addresses();
                      });
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _EditAddressDialog extends StatefulWidget {
  const _EditAddressDialog({required this.address});
  final Address address;

  @override
  State<_EditAddressDialog> createState() => _EditAddressDialogState();
}

class _EditAddressDialogState extends State<_EditAddressDialog> {
  late final List<TextEditingController> controllers;
  final form = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    controllers = [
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
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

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
      title: const Text('Edit address'),
      content: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < controllers.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                    controller: controllers[i],
                    decoration: InputDecoration(labelText: labels[i]),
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
            Navigator.pop(
              context,
              Address(
                id: widget.address.id,
                label: controllers[0].text,
                name: controllers[1].text,
                phone: controllers[2].text,
                line1: controllers[3].text,
                city: controllers[4].text,
                postalCode: controllers[5].text,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _AddressDialog extends StatefulWidget {
  const _AddressDialog();

  @override
  State<_AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<_AddressDialog> {
  final form = GlobalKey<FormState>();
  final controllers = List.generate(6, (_) => TextEditingController());

  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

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
      title: const Text('Add address'),
      content: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < controllers.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                    controller: controllers[i],
                    decoration: InputDecoration(labelText: labels[i]),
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
            Navigator.pop(
              context,
              AddressInput(
                label: controllers[0].text,
                name: controllers[1].text,
                phone: controllers[2].text,
                line1: controllers[3].text,
                city: controllers[4].text,
                postalCode: controllers[5].text,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
