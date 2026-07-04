// Placeholder scaffold for record_debt_dialog.dart
// This file should be completed against your final Debt model/service APIs.

import 'package:flutter/material.dart';
import '../../../models/customer.dart';

class RecordDebtDialog extends StatelessWidget {
  final Customer customer;

  const RecordDebtDialog({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Record Debt'),
      content: Text(
        'Scaffold generated. Customer: ${customer.fullName}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
