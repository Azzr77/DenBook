import 'package:flutter/material.dart';

import '../../../core/services/debt_service.dart';
import '../../../core/services/payment_service.dart';

import '../../../models/customer.dart';
import '../../../models/debt.dart';

class ReceivePaymentDialog extends StatefulWidget {
  final Customer customer;

  const ReceivePaymentDialog({
    super.key,
    required this.customer,
  });

  @override
  State<ReceivePaymentDialog> createState() =>
      _ReceivePaymentDialogState();
}

class _ReceivePaymentDialogState
    extends State<ReceivePaymentDialog> {

  final _formKey = GlobalKey<FormState>();

  final _amountController =
      TextEditingController();

  final _notesController =
      TextEditingController();

  bool _saving = false;

  List<Debt> _debts = [];

  Debt? _selectedDebt;
   
    @override
  void initState() {
    super.initState();

    _loadDebts();
  }
    Future<void> _loadDebts() async {
    final debts =
        await DebtService.instance
            .getOutstandingDebts(
      widget.customer.id!,
    );

    if (!mounted) return;

    setState(() {
      _debts = debts;

      if (debts.isNotEmpty) {
        _selectedDebt = debts.first;
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Receive Payment',
      ),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Customer',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              widget.customer.fullName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              widget.customer.customerCode,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Outstanding Balance: KSh ${widget.customer.balance.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 30),

            Form(
  key: _formKey,
  child: Column(
    children: [

      DropdownButtonFormField<Debt>(
        initialValue: _selectedDebt,
        decoration: const InputDecoration(
          labelText: 'Outstanding Debt',
          border: OutlineInputBorder(),
        ),
        items: _debts.map((debt) {
          return DropdownMenuItem(
            value: debt,
            child: Text(
              '${debt.reference}  •  Balance: KSh ${debt.balance.toStringAsFixed(2)}',
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            _selectedDebt = value;
          });
        },
        validator: (value) {
          if (value == null) {
            return 'Select a debt';
          }
          return null;
        },
      ),

      const SizedBox(height: 20),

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
          if (value == null || value.isEmpty) {
            return 'Enter amount';
          }
          return null;
        },
      ),

      const SizedBox(height: 20),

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
          ],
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
        : () async {
            debugPrint("STEP 1");

            if (!_formKey.currentState!.validate()) {
              debugPrint("Validation failed");
              return;
            }

            if (_selectedDebt == null) {
              debugPrint("No debt selected");
              return;
            }

            setState(() {
              _saving = true;
            });

            debugPrint("STEP 2");

            try {
              debugPrint("STEP 3");

              await PaymentService.instance.receivePayment(
                customer: widget.customer,
                debt: _selectedDebt!,
                amount: double.parse(
                  _amountController.text,
                ),
                notes: _notesController.text,
              );

              debugPrint("STEP 4");

              if (!mounted) return;

              Navigator.pop(context, true);

            } catch (e, s) {
              debugPrint("ERROR: $e");
              debugPrint(s.toString());

              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(e.toString()),
                ),
              );
            } finally {
              debugPrint("STEP 5");

              if (mounted) {
                setState(() {
                  _saving = false;
                });
              }
            }
          },
    icon: _saving
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          )
        : const Icon(Icons.payments),
    label: Text(
      _saving
          ? 'Saving...'
          : 'Receive Payment',
    ),
  ),
],
    );
  }
}