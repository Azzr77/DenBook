import 'package:flutter/material.dart';

import '../../../core/services/session_service.dart';

import '../dialogs/add_user_dialog.dart';
import '../widgets/users_table.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({
    super.key,
  });

  @override
  State<UsersScreen> createState() =>
      _UsersScreenState();
}

class _UsersScreenState
    extends State<UsersScreen> {
  final GlobalKey<UsersTableState> _tableKey =
      GlobalKey();

  Future<void> _addUser() async {
    if (!SessionService.instance.isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You do not have permission to add users.',
          ),
        ),
      );
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const AddUserDialog(),
    );

    if (result == true) {
      _tableKey.currentState?.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!SessionService.instance.isAdmin) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock,
              size: 80,
              color: Colors.red,
            ),
            SizedBox(height: 20),
            Text(
              'Access denied.\nAdministrator privileges required.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Users',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium,
              ),

              const Spacer(),

              ElevatedButton.icon(
                onPressed: _addUser,
                icon: const Icon(
                  Icons.person_add,
                ),
                label: const Text(
                  'Add User',
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: UsersTable(
                  key: _tableKey,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}