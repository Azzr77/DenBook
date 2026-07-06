import 'package:flutter/material.dart';

import '../../../core/services/payment_service.dart';
import '../../../models/payment.dart';

class EditPaymentDialog extends StatefulWidget {
  final Payment payment;

  const EditPaymentDialog({
    super.key,
    required this.payment,
  });

  @override
  State<EditPaymentDialog> createState() =>
      _EditPaymentDialogState();
}

class _EditPaymentDialogState
    extends State<EditPaymentDialog> {
  final _formKey =
      GlobalKey<FormState>();

  late final TextEditingController
      _amountController;

  late final TextEditingController
      _notesController;

  late DateTime _paymentDate;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _amountController =
        TextEditingController(
      text: widget.payment.amount
          .toStringAsFixed(2),
    );

    _notesController =
        TextEditingController(
      text: widget.payment.notes ?? '',
    );

    _paymentDate =
        widget.payment.paymentDate;
  }
    @override
  void dispose() {
    _amountController.dispose();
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
      final amount = double.parse(
        _amountController.text.trim(),
      );

      await PaymentService.instance.updatePayment(
        payment: widget.payment,
        amount: amount,
        paymentDate: _paymentDate,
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
        'Edit Payment',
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
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Payment Amount',
                    border: OutlineInputBorder(),
                    prefixText: 'KSh ',
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Enter payment amount';
                    }

                    final amount =
                        double.tryParse(value);

                    if (amount == null) {
                      return 'Invalid amount';
                    }

                    if (amount <= 0) {
                      return 'Amount must be greater than zero';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Payment Date',
                  ),
                  subtitle: Text(
                    '${_paymentDate.day}/${_paymentDate.month}/${_paymentDate.year}',
                  ),
                  trailing: const Icon(
                    Icons.calendar_today,
                  ),
                  onTap: () async {
                    final picked =
                        await showDatePicker(
                      context: context,
                      initialDate: _paymentDate,
                      firstDate:
                          DateTime(2020),
                      lastDate:
                          DateTime.now(),
                    );

                    if (picked != null) {
                      setState(() {
                        _paymentDate = picked;
                      });
                    }
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    border: OutlineInputBorder(),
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
                  child:
                      CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.save),
          label: const Text(
            'Save Changes',
          ),
        ),
      ],
    );
  }
}