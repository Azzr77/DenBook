import 'package:flutter/material.dart';

import '../../../core/services/customer_service.dart';
import '../../../models/customer.dart';

import '../widgets/customer_information_card.dart';
import '../widgets/balance_summary_card.dart';
import '../widgets/customer_action_buttons.dart';

import '../../debts/dialogs/record_debt_dialog.dart';
import '../../debts/widgets/debt_list.dart';
import '../../debts/dialogs/debt_details_dialog.dart';

import '../dialogs/edit_customer_dialog.dart';
import '../../payments/dialogs/receive_payment_dialog.dart';

class CustomerProfilePage extends StatefulWidget {
  final Customer customer;

  const CustomerProfilePage({
    super.key,
    required this.customer,
  });

  @override
  State<CustomerProfilePage> createState() =>
      _CustomerProfilePageState();
}

class _CustomerProfilePageState
    extends State<CustomerProfilePage> {
  late Customer _customer;

  bool _loading = true;

  final GlobalKey<DebtListState> _debtListKey =
      GlobalKey<DebtListState>();

  @override
  void initState() {
    super.initState();

    _customer = widget.customer;

    _refreshCustomer();
  }

  Future<void> _refreshCustomer() async {
    if (_customer.id == null) {
      setState(() {
        _loading = false;
      });
      return;
    }

    final customer =
        await CustomerService.instance.getCustomer(
      _customer.id!,
    );

    if (!mounted) return;

    if (customer != null) {
      _customer = customer;
    }

    setState(() {
      _loading = false;
    });
  }

  Future<void> _recordDebt() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => RecordDebtDialog(
        customer: _customer,
      ),
    );

    if (result == true) {
      await _refreshCustomer();

      _debtListKey.currentState?.refresh();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Debt recorded successfully.',
          ),
        ),
      );
    }
  }

  Future<void> _receivePayment() async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => ReceivePaymentDialog(
  customer: _customer,
  
  ),
  );
  

  if (result == true) {
    await _refreshCustomer();

    _debtListKey.currentState?.refresh();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Payment recorded successfully.',
        ),
      ),
    );
  }
}

  Future<void> _editCustomer() async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => EditCustomerDialog(
      customer: _customer,
    ),
  );

  if (result == true) {
    await _refreshCustomer();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Customer updated successfully.',
        ),
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_customer.fullName),
      ),
      body: _loading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding:
                  const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  CustomerInformationCard(
                    customer: _customer,
                  ),

                  const SizedBox(height: 24),

                  BalanceSummaryCard(
                    customer: _customer,
                  ),

                  const SizedBox(height: 24),

                  CustomerActionButtons(
                    onRecordDebt: _recordDebt,
                    onReceivePayment:
                        _receivePayment,
                    onEditCustomer:
                        _editCustomer,
                  ),

                  const SizedBox(height: 32),

                  const Text(
                    'Debt History',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  DebtList(
                    key: _debtListKey,
                    customerId: _customer.id!,
                  onDebtTap: (debt) async {
                    await showDialog(
                    context: context,
                    builder: (_) => DebtDetailsDialog(
                    debt: debt,
                    customer: _customer,
                    ),
                  );

                  await _refreshCustomer();
                  _debtListKey.currentState?.refresh();
                },
                  ),
                ],
              ),
            ),
    );
  }
}