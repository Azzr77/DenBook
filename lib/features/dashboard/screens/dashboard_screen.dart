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
import '../../statements/screens/statement_screen.dart';
import '../../../models/dashboard_activity.dart';
import '../../reports/screens/reports_screen.dart';
import '../../users/screens/users_screen.dart';
import '../../settings/screens/settings_screen.dart';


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

double _monthlyCollections = 0;

int _customerCount = 0;

int _userCount = 0;

int _debtCount = 0;

List<DashboardActivity> _recentActivity = [];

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

  final debts =
      await DashboardService.instance
          .totalDebts();

  final monthly =
      await DashboardService.instance
          .monthlyCollections();

  final activity =
      await DashboardService.instance
          .recentActivity();

  if (!mounted) return;

  setState(() {
    _outstandingDebt = outstanding;
    _todaysCollections = collections;
    _customerCount = customers;
    _userCount = users;
    _debtCount = debts;
    _monthlyCollections = monthly;
    _recentActivity = activity;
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

    if (!mounted) return;

    setState(() {
      _selectedIndex = 1;
    });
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

    if (!mounted) return;

    setState(() {
      _selectedIndex = 2;
    });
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

    if (!mounted) return;

    setState(() {
      _selectedIndex = 3;
    });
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
  setState(() {
    _selectedIndex = 4;
  });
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
        return const StatementScreen();

      case 5:
  return const ReportsScreen();

case 6:
  if (!SessionService.instance.isAdmin) {
    return const Center(
      child: Text(
        'Access denied.',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
  return const UsersScreen();

case 7:
  if (!SessionService.instance.isAdmin) {
    return const Center(
      child: Text(
        'Access denied.',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
  return const SettingsScreen();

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DashboardHeader(
              businessName:
                  _business?.businessName ??
                      'Loading...',
              userName: userName,
            ),

            const SizedBox(height: 35),

            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: 1.25,
              physics:
                  const NeverScrollableScrollPhysics(),
              children: [

  DashboardCard(
    icon: Icons.people,
    title: "Customers",
    value: _loadingStats
        ? "..."
        : _customerCount.toString(),
    onTap: () {
      setState(() {
        _selectedIndex = 1;
      });
    },
  ),

  DashboardCard(
    icon: Icons.receipt_long,
    title: "Total Debts",
    value: _loadingStats
        ? "..."
        : _debtCount.toString(),
    onTap: () {
      setState(() {
        _selectedIndex = 2;
      });
    },
  ),

  DashboardCard(
    icon: Icons.account_balance_wallet,
    title: "Outstanding",
    value: _loadingStats
        ? "..."
        : "KSh ${_outstandingDebt.toStringAsFixed(2)}",
    onTap: () {
      setState(() {
        _selectedIndex = 2;
      });
    },
  ),

  DashboardCard(
    icon: Icons.payments,
    title: "Today's Collections",
    value: _loadingStats
        ? "..."
        : "KSh ${_todaysCollections.toStringAsFixed(2)}",
    onTap: () {
      setState(() {
        _selectedIndex = 3;
      });
    },
  ),

  DashboardCard(
    icon: Icons.calendar_month,
    title: "This Month",
    value: _loadingStats
        ? "..."
        : "KSh ${_monthlyCollections.toStringAsFixed(2)}",
    onTap: () {
      setState(() {
        _selectedIndex = 3;
      });
    },
  ),

  if (SessionService.instance.isAdmin)
  DashboardCard(
    icon: Icons.group,
    title: "Users",
    value: _loadingStats
        ? "..."
        : _userCount.toString(),
    onTap: () {
      setState(() {
        _selectedIndex = 6;
      });
    },
  ),

],
            ),

            const SizedBox(height: 40),

            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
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
                  onPressed:
                      _quickReceivePayment,
                ),

                QuickActionButton(
                  icon: Icons.receipt_long,
                  label:
                      "Customer Statement",
                  onPressed:
                      _customerStatement,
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

            Card(
  elevation: 2,
  child: Padding(
    padding: const EdgeInsets.all(20),
    child: _recentActivity.isEmpty
        ? const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Text(
                "No recent activity.",
                style: TextStyle(
                  fontSize: 16,
                ),
              ),
            ),
          )
        : ListView.separated(
            shrinkWrap: true,
            physics:
                const NeverScrollableScrollPhysics(),
            itemCount:
                _recentActivity.length,
            separatorBuilder:
                (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final activity =
                  _recentActivity[index];

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      activity.isPayment
                          ? Colors.green
                              .withValues(
                                alpha: .15,
                              )
                          : Colors.orange
                              .withValues(
                                alpha: .15,
                              ),
                  child: Icon(
                    activity.isPayment
                        ? Icons.payments
                        : Icons.receipt_long,
                    color: activity.isPayment
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),

                title: Text(
                  activity.title,
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                subtitle: Text(
                  activity.subtitle,
                ),

                trailing: Text(
                  "${activity.dateTime.day}/${activity.dateTime.month} "
                  "${activity.dateTime.hour.toString().padLeft(2, '0')}:"
                  "${activity.dateTime.minute.toString().padLeft(2, '0')}",
                ),
              );
            },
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
    