import 'package:flutter/material.dart';

class CustomerActionButtons extends StatelessWidget {
  final VoidCallback onRecordDebt;
  final VoidCallback onReceivePayment;
  final VoidCallback onEditCustomer;

  const CustomerActionButtons({
    super.key,
    required this.onRecordDebt,
    required this.onReceivePayment,
    required this.onEditCustomer,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        ElevatedButton.icon(
          onPressed: onRecordDebt,
          icon: const Icon(Icons.add_card),
          label: const Text("Record Debt"),
        ),
        ElevatedButton.icon(
          onPressed: onReceivePayment,
          icon: const Icon(Icons.payments),
          label: const Text("Receive Payment"),
        ),
        OutlinedButton.icon(
          onPressed: onEditCustomer,
          icon: const Icon(Icons.edit),
          label: const Text("Edit Customer"),
        ),
      ],
    );
  }
}