import 'package:flutter/material.dart';

import '../../../models/business.dart';
import '../../../repositories/business_repository.dart';

class EditBusinessDialog extends StatefulWidget {
  final Business business;

  const EditBusinessDialog({
    super.key,
    required this.business,
  });

  @override
  State<EditBusinessDialog> createState() =>
      _EditBusinessDialogState();
}

class _EditBusinessDialogState
    extends State<EditBusinessDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _businessController;
  late final TextEditingController _ownerController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _currencyController;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _businessController = TextEditingController(
      text: widget.business.businessName,
    );

    _ownerController = TextEditingController(
      text: widget.business.ownerName,
    );

    _phoneController = TextEditingController(
      text: widget.business.phone,
    );

    _addressController = TextEditingController(
      text: widget.business.address,
    );

    _currencyController = TextEditingController(
      text: widget.business.currency,
    );
  }

  @override
  void dispose() {
    _businessController.dispose();
    _ownerController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _currencyController.dispose();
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
      final updated = widget.business.copyWith(
        businessName:
            _businessController.text.trim(),
        ownerName:
            _ownerController.text.trim(),
        phone: _phoneController.text.trim(),
        address:
            _addressController.text.trim(),
        currency:
            _currencyController.text.trim(),
        updatedAt: DateTime.now(),
      );

      await BusinessRepository.instance
          .updateBusiness(updated);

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

  Widget _field(
    TextEditingController controller,
    String label,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border:
              const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null ||
              value.trim().isEmpty) {
            return '$label is required';
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Edit Business Information',
      ),
      content: SizedBox(
        width: 550,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                _field(
                  _businessController,
                  'Business Name',
                ),
                _field(
                  _ownerController,
                  'Owner Name',
                ),
                _field(
                  _phoneController,
                  'Phone',
                ),
                _field(
                  _addressController,
                  'Address',
                ),
                _field(
                  _currencyController,
                  'Currency',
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
          onPressed:
              _saving ? null : _save,
          icon: const Icon(
            Icons.save,
          ),
          label: Text(
            _saving
                ? 'Saving...'
                : 'Save Changes',
          ),
        ),
      ],
    );
  }
}
