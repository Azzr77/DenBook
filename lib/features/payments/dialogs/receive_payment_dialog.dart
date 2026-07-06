import 'package:flutter/material.dart';

import '../../../core/services/customer_service.dart';
import '../../../models/customer.dart';

class ReceivePaymentDialog extends StatefulWidget {
  const ReceivePaymentDialog({
    super.key,
  });

  @override
  State<ReceivePaymentDialog> createState() =>
      _ReceivePaymentDialogState();
}

class _ReceivePaymentDialogState
    extends State<ReceivePaymentDialog> {

  List<Customer> _customers = [];

  Customer? _selectedCustomer;

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    final customers =
        await CustomerService.instance.getAllCustomers();

    if (!mounted) return;

    setState(() {
      _customers = customers;
      _loading = false;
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
        child: _loading
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  DropdownButtonFormField<Customer>(
                    value: _selectedCustomer,
                    decoration: const InputDecoration(
                      labelText: 'Customer',
                      border: OutlineInputBorder(),
                    ),
                    items: _customers.map((customer) {
                      return DropdownMenuItem(
                        value: customer,
                        child: Text(customer.fullName),
                      );
                    }).toList(),
                    onChanged: (customer) {
                      setState(() {
                        _selectedCustomer = customer;
                      });
                    },
                  ),

                ],
              ),
      ),

      actions: [

        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),

        ElevatedButton(
          onPressed: _selectedCustomer == null
              ? null
              : () {},
          child: const Text(
            'Next',
          ),
        ),
      ],
    );
  }
}