import 'package:flutter/material.dart';

import '../../../core/services/customer_service.dart';
import '../../../models/customer.dart';

class CustomerPickerDialog extends StatefulWidget {
  const CustomerPickerDialog({super.key});

  @override
  State<CustomerPickerDialog> createState() =>
      _CustomerPickerDialogState();
}

class _CustomerPickerDialogState
    extends State<CustomerPickerDialog> {
  final TextEditingController _searchController =
      TextEditingController();

  bool _loading = true;

  List<Customer> _customers = [];

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  Future<void> _search(String value) async {
    final customers =
        await CustomerService.instance.searchCustomers(
      value,
    );

    if (!mounted) return;

    setState(() {
      _customers = customers;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Select Customer',
      ),
      content: SizedBox(
        width: 550,
        height: 500,
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search customer...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _search,
            ),

            const SizedBox(height: 20),

            Expanded(
              child: _loading
                  ? const Center(
                      child:
                          CircularProgressIndicator(),
                    )
                  : _customers.isEmpty
                      ? const Center(
                          child: Text(
                            'No customers found.',
                          ),
                        )
                      : ListView.separated(
                          itemCount: _customers.length,
                          separatorBuilder: (_, __) =>
                              const Divider(
                            height: 1,
                          ),
                          itemBuilder: (context, index) {
                            final customer =
                                _customers[index];

                            return ListTile(
                              leading: CircleAvatar(
                                child: Text(
                                  customer.fullName[0]
                                      .toUpperCase(),
                                ),
                              ),
                              title: Text(
                                customer.fullName,
                              ),
                              subtitle: Text(
                                customer.phone,
                              ),
                              trailing: Text(
                                customer.customerCode,
                                style: const TextStyle(
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                              onTap: () {
                                Navigator.pop(
                                  context,
                                  customer,
                                );
                              },
                            );
                          },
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
            'Cancel',
          ),
        ),
      ],
    );
  }
}