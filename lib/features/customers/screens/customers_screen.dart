import 'package:flutter/material.dart';

import '../../../core/services/customer_service.dart';
import '../../../models/customer.dart';

import '../../../shared/widgets/status_badge.dart';
import '../../../shared/utils/currency_formatter.dart';

import '../dialogs/add_customer_dialog.dart';
import '../pages/customer_profile_page.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final TextEditingController _searchController = TextEditingController();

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
    setState(() {
      _loading = true;
    });

    final customers = await CustomerService.instance.getAllCustomers();

    if (!mounted) return;

    setState(() {
      _customers = customers;
      _loading = false;
    });
  }

  Future<void> _search(String value) async {
    final customers =
        await CustomerService.instance.searchCustomers(value);

    if (!mounted) return;

    setState(() {
      _customers = customers;
    });
  }

  Future<void> _addCustomer() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const AddCustomerDialog(),
    );

    if (result == true) {
      await _loadCustomers();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Customer added successfully.'),
        ),
      );
    }
  }

  void _openCustomer(Customer customer) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerProfilePage(
          customer: customer,
        ),
      ),
    ).then((_) => _loadCustomers());
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Customers',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const Spacer(),
              SizedBox(
                width: 320,
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search customers...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: _search,
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: _addCustomer,
                icon: const Icon(Icons.person_add),
                label: const Text('Add Customer'),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Expanded(
            child: Card(
              elevation: 2,
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : _customers.isEmpty
                      ? const Center(
                          child: Text(
                            'No customers found.',
                            style: TextStyle(fontSize: 18),
                          ),
                        )
                      : Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(12),
                                child: DataTable(
                                  columnSpacing: 32,
                                  headingRowHeight: 52,
                                  dataRowMinHeight: 58,
                                  dataRowMaxHeight: 72,
                                  columns: const [
                                    DataColumn(
                                      label: Text(
                                        'Code',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'Customer',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'Phone',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      numeric: true,
                                      label: Text(
                                        'Balance',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'Status',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'Actions',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                  rows: _customers.map((customer) {
                                    return DataRow(
                                      onSelectChanged: (_) =>
                                          _openCustomer(customer),
                                      cells: [
                                        DataCell(
                                          Text(customer.customerCode),
                                        ),
                                        DataCell(
                                          Text(customer.fullName),
                                        ),
                                        DataCell(
                                          Text(customer.phone),
                                        ),
                                        DataCell(
                                          Text(
                                            CurrencyFormatter.format(
                                              customer.balance,
                                            ),
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: customer.balance > 0
                                                  ? Colors.red
                                                  : Colors.green,
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          StatusBadge(
                                            active: customer.isActive,
                                          ),
                                        ),
                                        DataCell(
                                          IconButton(
                                            tooltip: 'Open Profile',
                                            icon: const Icon(
                                              Icons.arrow_forward_ios,
                                            ),
                                            onPressed: () =>
                                                _openCustomer(customer),
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                border: Border(
                                  top: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                              ),
                              child: Text(
                                'Total Customers: ${_customers.length}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
            ),
          ),
        ],
      ),
    );
  }
}