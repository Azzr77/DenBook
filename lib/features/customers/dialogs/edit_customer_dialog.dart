import 'package:flutter/material.dart';

import '../../../core/services/customer_service.dart';
import '../../../models/customer.dart';

class EditCustomerDialog extends StatefulWidget {
  final Customer customer;

  const EditCustomerDialog({
    super.key,
    required this.customer,
  });

  @override
  State<EditCustomerDialog> createState() =>
      _EditCustomerDialogState();
}

class _EditCustomerDialogState
    extends State<EditCustomerDialog> {

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _idController;
  late final TextEditingController _addressController;
  late final TextEditingController _creditLimitController;
  late final TextEditingController _notesController;

  bool _active = true;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    final customer = widget.customer;

    _nameController =
        TextEditingController(
      text: customer.fullName,
    );

    _phoneController =
        TextEditingController(
      text: customer.phone,
    );

    _emailController =
        TextEditingController(
      text: customer.email ?? '',
    );

    _idController =
        TextEditingController(
      text: customer.idNumber ?? '',
    );

    _addressController =
        TextEditingController(
      text: customer.address ?? '',
    );

    _creditLimitController =
        TextEditingController(
      text: customer.creditLimit.toString(),
    );

    _notesController =
        TextEditingController(
      text: customer.notes ?? '',
    );

    _active = customer.isActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _idController.dispose();
    _addressController.dispose();
    _creditLimitController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  Future<void> _save() async {
  if (!_formKey.currentState!.validate()) {
    return;
  }

  setState(() {
    _saving = true;
  });

  try {
    final updatedCustomer = widget.customer.copyWith(
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      idNumber: _idController.text.trim().isEmpty
          ? null
          : _idController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      creditLimit: double.tryParse(
            _creditLimitController.text,
          ) ??
          0,
      isActive: _active,
      updatedAt: DateTime.now(),
    );

    await CustomerService.instance.updateCustomer(
      updatedCustomer,
    );

    if (!mounted) return;

    Navigator.pop(context, true);
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString()),
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        _saving = false;
      });
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Edit Customer',
      ),

      content: SizedBox(
        width: 550,

        child: Form(
          key: _formKey,

          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
  controller: _nameController,
  decoration: const InputDecoration(
    labelText: 'Full Name',
    border: OutlineInputBorder(),
  ),
  validator: (value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter customer name';
    }
    return null;
  },
),

const SizedBox(height: 16),

TextFormField(
  controller: _phoneController,
  decoration: const InputDecoration(
    labelText: 'Phone',
    border: OutlineInputBorder(),
  ),
  validator: (value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter phone number';
    }
    return null;
  },
),

const SizedBox(height: 16),

TextFormField(
  controller: _emailController,
  decoration: const InputDecoration(
    labelText: 'Email',
    border: OutlineInputBorder(),
  ),
),

const SizedBox(height: 16),

TextFormField(
  controller: _idController,
  decoration: const InputDecoration(
    labelText: 'ID Number',
    border: OutlineInputBorder(),
  ),
),

const SizedBox(height: 16),

TextFormField(
  controller: _addressController,
  decoration: const InputDecoration(
    labelText: 'Address',
    border: OutlineInputBorder(),
  ),
),

const SizedBox(height: 16),

TextFormField(
  controller: _creditLimitController,
  keyboardType: const TextInputType.numberWithOptions(
    decimal: true,
  ),
  decoration: const InputDecoration(
    labelText: 'Credit Limit',
    prefixText: 'KSh ',
    border: OutlineInputBorder(),
  ),
),

const SizedBox(height: 16),

TextFormField(
  controller: _notesController,
  maxLines: 4,
  decoration: const InputDecoration(
    labelText: 'Notes',
    border: OutlineInputBorder(),
    alignLabelWithHint: true,
  ),
),

const SizedBox(height: 20),

SwitchListTile(
  value: _active,
  onChanged: (value) {
    setState(() {
      _active = value;
    });
  },
  title: const Text(
    'Customer Active',
  ),
  subtitle: const Text(
    'Inactive customers cannot receive new debts.',
  ),
  contentPadding: EdgeInsets.zero,
),
              ],
            ),
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: _saving
              ? null
              : () => Navigator.pop(context),
          child: const Text(
            'Cancel',
          ),
        ), 

        ElevatedButton.icon(
          onPressed: _saving
              ? null
              : _save,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.save),
          label: Text(
            _saving
                ? 'Saving...'
                : 'Save',
          ),
        ),
      ],
    );
  }
}