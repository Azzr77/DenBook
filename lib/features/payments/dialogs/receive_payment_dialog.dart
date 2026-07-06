import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/services/customer_service.dart';
import '../../../core/services/debt_service.dart';
import '../../../core/services/payment_service.dart';

import '../../../models/customer.dart';
import '../../../models/debt.dart';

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
  final _formKey =
      GlobalKey<FormState>();

  final _amountController =
      TextEditingController();

  final _notesController =
      TextEditingController();

  List<Customer> _customers = [];

  List<Debt> _debts = [];

  Customer? _selectedCustomer;

  Debt? _selectedDebt;

  DateTime _paymentDate =
      DateTime.now();

  bool _loading = true;

  bool _loadingDebts = false;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    final customers =
        await CustomerService.instance
            .getAllCustomers();

    if (!mounted) return;

    setState(() {
      _customers = customers;
      _loading = false;
    });
  }

  Future<void> _loadDebts(
    Customer customer,
  ) async {
    setState(() {
      _loadingDebts = true;
      _selectedDebt = null;
      _debts = [];
    });

    final debts =
        await DebtService.instance
            .getOutstandingDebts(
      customer.id!,
    );

    if (!mounted) return;

    setState(() {
      _debts = debts;
      _loadingDebts = false;
    });
  }

  Future<void> _pickDate() async {
    final picked =
        await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked == null) return;

    setState(() {
      _paymentDate = picked;
    });
  }

  Future<void> _savePayment() async {
    if (!_formKey.currentState!
        .validate()) {
      return;
    }

    if (_selectedDebt == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Select a debt.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      await PaymentService.instance
          .receivePayment(
        debt: _selectedDebt!,
        amount: double.parse(
          _amountController.text,
        ),
        paymentDate: _paymentDate,
        notes: _notesController
                .text
                .trim()
                .isEmpty
            ? null
            : _notesController.text
                .trim(),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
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
        'Receive Payment',
      ),
      content: SizedBox(
        width: 520,
        child: _loading
            ? const Center(
                child:
                    CircularProgressIndicator(),
              )
            : Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .stretch,
                    children: [
                      DropdownButtonFormField<Customer>(
  initialValue: _selectedCustomer,
  decoration: const InputDecoration(
    labelText: 'Customer',
    border: OutlineInputBorder(),
  ),
  items: _customers.map((customer) {
    return DropdownMenuItem<Customer>(
      value: customer,
      child: Text(customer.fullName),
    );
  }).toList(),
  onChanged: (customer) async {
    if (customer == null) return;

    setState(() {
      _selectedCustomer = customer;
    });

    await _loadDebts(customer);
  },
  validator: (value) {
    if (value == null) {
      return 'Select a customer';
    }
    return null;
  },
),

const SizedBox(height: 16),

if (_loadingDebts)
  const Center(
    child: Padding(
      padding: EdgeInsets.all(16),
      child: CircularProgressIndicator(),
    ),
  ),

if (!_loadingDebts &&
    _selectedCustomer != null)
  DropdownButtonFormField<Debt>(
    initialValue: _selectedDebt,
    decoration: const InputDecoration(
      labelText: 'Outstanding Debt',
      border: OutlineInputBorder(),
    ),
    items: _debts.map((debt) {
      return DropdownMenuItem<Debt>(
        value: debt,
        child: Text(
          '${debt.reference} • Balance: KSh ${debt.balance.toStringAsFixed(2)}',
        ),
      );
    }).toList(),
    onChanged: (debt) {
      setState(() {
        _selectedDebt = debt;
      });
    },
    validator: (value) {
      if (value == null) {
        return 'Select a debt';
      }
      return null;
    },
  ),

if (_selectedDebt != null) ...[
  const SizedBox(height: 16),

  Card(
    color: Colors.blue.shade50,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            _selectedDebt!.description,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Outstanding Balance: KSh ${_selectedDebt!.balance.toStringAsFixed(2)}',
          ),
        ],
      ),
    ),
  ),
],

const SizedBox(height: 16),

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
      return 'Enter amount';
    }

    final amount =
        double.tryParse(value);

    if (amount == null) {
      return 'Invalid amount';
    }

    if (amount <= 0) {
      return 'Amount must be greater than zero';
    }

    if (_selectedDebt != null &&
        amount > _selectedDebt!.balance) {
      return 'Cannot exceed outstanding balance';
    }

    return null;
  },
),

const SizedBox(height: 16),

InkWell(
  onTap: _pickDate,
  borderRadius:
      BorderRadius.circular(8),
  child: InputDecorator(
    decoration: const InputDecoration(
      labelText: 'Payment Date',
      border: OutlineInputBorder(),
    ),
    child: Text(
      DateFormat(
        'dd MMM yyyy',
      ).format(_paymentDate),
    ),
  ),
),

const SizedBox(height: 16),

TextFormField(
  controller: _notesController,
  decoration: const InputDecoration(
    labelText: 'Notes (Optional)',
    border: OutlineInputBorder(),
  ),
  maxLines: 3,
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
              : () {
                  Navigator.pop(context);
                },
          child: const Text(
            'Cancel',
          ),
        ),
        ElevatedButton.icon(
          onPressed: _saving
              ? null
              : _savePayment,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child:
                      CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Icon(
                  Icons.payments,
                ),
          label: Text(
            _saving
                ? 'Saving...'
                : 'Receive Payment',
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}