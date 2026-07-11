import 'package:flutter/material.dart';

import '../../../models/customer.dart';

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

            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'The payment wizard will appear here in the next step.\n\n'
                  'It will allow you to:\n'
                  '• Select an outstanding debt\n'
                  '• Enter payment amount\n'
                  '• Record the payment\n'
                  '• Update balances automatically',
                  style: TextStyle(
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.pop(context),
          child: const Text(
            'Close',
          ),
        ),
      ],
    );
  }
}