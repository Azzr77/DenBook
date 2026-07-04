import 'package:flutter/material.dart';

import '../../../core/services/session_service.dart';
import '../../../repositories/business_repository.dart';
import '../../../models/business.dart';

import '../../auth/screens/login_screen.dart';
import '../../customers/screens/customers_screen.dart';

import '../widgets/dashboard_sidebar.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/quick_action_button.dart';


class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Business? _business;

  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadBusiness();
  }

  Future<void> _loadBusiness() async {
    final business = await BusinessRepository.instance.getBusiness();

    if (!mounted) return;

    setState(() {
      _business = business;
    });
  }

  void _logout() {
    SessionService.instance.logout();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = SessionService.instance.currentUser;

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
              padding: const EdgeInsets.all(30),
              child: _buildContent(
                currentUser?.fullName ?? "User",
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(String userName) {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard(userName);

      case 1:
        return const CustomersScreen();

      case 2:
        return const Center(
          child: Text(
            "Debts Module\nComing Soon",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        );

      case 3:
        return const Center(
          child: Text(
            "Payments Module\nComing Soon",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        );

      case 4:
        return const Center(
          child: Text(
            "Statements Module\nComing Soon",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        );

      case 5:
        return const Center(
          child: Text(
            "Reports Module\nComing Soon",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        );

      case 6:
        return const Center(
          child: Text(
            "Users Module\nComing Soon",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        );

      case 7:
        return const Center(
          child: Text(
            "Settings Module\nComing Soon",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        );

      default:
        return _buildDashboard(userName);
    }
  }

  Widget _buildDashboard(String userName) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardHeader(
            businessName: _business?.businessName ?? "Loading...",
            userName: userName,
          ),

          const SizedBox(height: 35),

          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 1.8,
            physics: const NeverScrollableScrollPhysics(),
            children: const [
              DashboardCard(
                icon: Icons.account_balance_wallet,
                title: "Outstanding Debt",
                value: "KSh 0",
              ),
              DashboardCard(
                icon: Icons.payments,
                title: "Today's Collections",
                value: "KSh 0",
              ),
              DashboardCard(
                icon: Icons.people,
                title: "Customers",
                value: "0",
              ),
              DashboardCard(
                icon: Icons.person,
                title: "Users",
                value: "1",
              ),
            ],
          ),

          const SizedBox(height: 40),

          const Text(
            "Quick Actions",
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
                onPressed: () {},
              ),
              QuickActionButton(
                icon: Icons.add_card,
                label: "Record Debt",
                onPressed: () {},
              ),
              QuickActionButton(
                icon: Icons.payments,
                label: "Receive Payment",
                onPressed: () {},
              ),
              QuickActionButton(
                icon: Icons.receipt_long,
                label: "Customer Statement",
                onPressed: () {},
              ),
            ],
          ),

          const SizedBox(height: 40),

          const Text(
            "Recent Activity",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                "Audit log will appear here.",
                style: TextStyle(
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}