import 'package:flutter/material.dart';
import '../../../core/services/session_service.dart';
import '../../../repositories/business_repository.dart';
import '../../../models/business.dart';
import '../../../models/customer.dart';
import '../dashboard_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../../customers/screens/customers_screen.dart';
import '../../debts/screens/debts_screen.dart';
import '../../payments/screens/payments_screen.dart';
import '../widgets/dashboard_sidebar.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/quick_action_button.dart';
import '../../../core/services/dashboard_service.dart';
import '../../customers/dialogs/add_customer_dialog.dart';
import '../../customers/dialogs/customer_picker_dialog.dart';
import '../../debts/dialogs/record_debt_dialog.dart';
import '../../payments/dialogs/receive_payment_dialog.dart';


class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState
    extends State<DashboardScreen> {

  Business? _business;

  double _outstandingDebt = 0;

double _todaysCollections = 0;

int _customerCount = 0;

int _userCount = 0;

bool _loadingStats = true;

  final DashboardProvider _dashboard =
      DashboardProvider();

  int _selectedIndex = 0;

  @override
void initState() {
  super.initState();

  _loadBusiness();
  _loadStatistics();
    _dashboard.load();
  }

  Future<void> _loadBusiness() async {
    final business =
        await BusinessRepository.instance
            .getBusiness();

    if (!mounted) return;

    setState(() {
      _business = business;
    });
  }

  Future<void> _loadStatistics() async {
  final outstanding =
      await DashboardService.instance
          .totalOutstandingDebt();

  final collections =
      await DashboardService.instance
          .todaysCollections();

  final customers =
      await DashboardService.instance
          .totalCustomers();

  final users =
      await DashboardService.instance
          .totalUsers();

  if (!mounted) return;

  setState(() {
    _outstandingDebt = outstanding;
    _todaysCollections = collections;
    _customerCount = customers;
    _userCount = users;
    _loadingStats = false;
  });
}
  Future<void> _quickAddCustomer() async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => const AddCustomerDialog(),
  );

  if (result == true) {
    await _loadStatistics();
  }
}
  Future<void> _quickRecordDebt() async {
  final Customer? customer =
      await showDialog<Customer>(
    context: context,
    builder: (_) => const CustomerPickerDialog(),
  );

  if (!mounted || customer == null) return;

  final result = await showDialog<bool>(
    context: context,
    builder: (_) => RecordDebtDialog(
      customer: customer,
    ),
  );

  if (result == true) {
    await _loadStatistics();
  }
}
  Future<void> _quickReceivePayment() async {
  final Customer? customer =
      await showDialog<Customer>(
    context: context,
    builder: (_) => const CustomerPickerDialog(),
  );

  if (!mounted || customer == null) return;

  final result = await showDialog<bool>(
    context: context,
    builder: (_) => ReceivePaymentDialog(
      customer: customer,
    ),
  );

  if (result == true) {
    await _loadStatistics();
  }
}


  void _logout() {
    SessionService.instance.logout();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const LoginScreen(),
      ),
      (route) => false,
    );
  }

  void _customerStatement() {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Statements module is next.',
      ),
    ),
  );
}
    @override
  Widget build(BuildContext context) {
    final currentUser =
        SessionService.instance.currentUser;

    return Scaffold(
      body: Row(
        children: [
          DashboardSidebar(
            selectedIndex: _selectedIndex,
            onSelected: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            onLogout: _logout,
          ),

          Expanded(
            child: Padding(
              padding:
                  const EdgeInsets.all(30),
              child: _buildContent(
                currentUser?.fullName ??
                    'User',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    String userName,
  ) {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard(
          userName,
        );

      case 1:
        return const CustomersScreen();

      case 2:
        return const DebtsScreen();

      case 3:
        return const PaymentsScreen();

      case 4:
        return const Center(
          child: Text(
            'Statements Module\nComing Soon',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        );

      case 5:
        return const Center(
          child: Text(
            'Reports Module\nComing Soon',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        );

      case 6:
        return const Center(
          child: Text(
            'Users Module\nComing Soon',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        );

      case 7:
        return const Center(
          child: Text(
            'Settings Module\nComing Soon',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        );

      default:
        return _buildDashboard(
          userName,
        );
    }
  }
    Widget _buildDashboard(
    String userName,
  ) {
    return AnimatedBuilder(
      animation: _dashboard,
      builder: (context, _) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              DashboardHeader(
                businessName:
                    _business?.businessName ??
                        'Loading...',
                userName: userName,
              ),

              const SizedBox(height: 35),

              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 1.8,
                physics:
                    const NeverScrollableScrollPhysics(),
                children: [
  DashboardCard(
    icon: Icons.account_balance_wallet,
    title: "Outstanding Debt",
    value: _loadingStats
        ? "..."
        : "KSh ${_outstandingDebt.toStringAsFixed(2)}",
  ),

  DashboardCard(
    icon: Icons.payments,
    title: "Today's Collections",
    value: _loadingStats
        ? "..."
        : "KSh ${_todaysCollections.toStringAsFixed(2)}",
  ),

  DashboardCard(
    icon: Icons.people,
    title: "Customers",
    value: _loadingStats
        ? "..."
        : _customerCount.toString(),
  ),

  DashboardCard(
    icon: Icons.person,
    title: "Users",
    value: _loadingStats
        ? "..."
        : _userCount.toString(),
  ),
],
                
              ),

              const SizedBox(height: 40),

              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Wrap(
  spacing: 20,
  runSpacing: 20,
  children: [
    QuickActionButton(
      icon: Icons.person_add,
      label: "Add Customer",
      onPressed: _quickAddCustomer,
    ),
    QuickActionButton(
      icon: Icons.add_card,
      label: "Record Debt",
      onPressed: _quickRecordDebt,
    ),
    QuickActionButton(
      icon: Icons.payments,
      label: "Receive Payment",
      onPressed: _quickReceivePayment,
    ),
    QuickActionButton(
      icon: Icons.receipt_long,
      label: "Customer Statement",
      onPressed: _customerStatement,
    ),
  ],
),

              const SizedBox(height: 40),

              const Text(
                'Recent Activity',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              const Card(
                child: Padding(
                  padding:
                      EdgeInsets.all(20),
                  child: Text(
                    'Audit log will appear here.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  }