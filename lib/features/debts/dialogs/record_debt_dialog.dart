import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/services/debt_service.dart';
import '../../../models/customer.dart';

class RecordDebtDialog extends StatefulWidget {
  final Customer customer;

  const RecordDebtDialog({
    super.key,
    required this.customer,
  });

  @override
  State<RecordDebtDialog> createState() =>
      _RecordDebtDialogState();
}

class _RecordDebtDialogState
    extends State<RecordDebtDialog> {
  final _formKey = GlobalKey<FormState>();

  final _descriptionController =
      TextEditingController();

  final _amountController =
      TextEditingController();

  final _notesController =
      TextEditingController();

  final DateTime _debtDate = DateTime.now();

  DateTime? _dueDate;

  bool _saving = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      _dueDate = picked;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      await DebtService.instance.createDebt(
        customer: widget.customer,
        description:
            _descriptionController.text.trim(),
        amount: double.parse(
          _amountController.text.trim(),
        ),
        debtDate: _debtDate,
        dueDate: _dueDate,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );

      setState(() {
        _saving = false;
      });
    }
  }
    @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Record Debt - ${widget.customer.fullName}',
      ),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Description is required.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: 'KSh ',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Amount is required.';
                    }

                    final amount =
                        double.tryParse(value);

                    if (amount == null ||
                        amount <= 0) {
                      return 'Enter a valid amount.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                InkWell(
                  onTap: _pickDueDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Due Date',
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      _dueDate == null
                          ? 'Same as debt date'
                          : DateFormat(
                              'dd MMM yyyy',
                            ).format(_dueDate!),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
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
                : 'Record Debt',
          ),
        ),
      ],
    );
  }
  }