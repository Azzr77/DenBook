import 'package:flutter/material.dart';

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
    final result =
        await showDialog<bool>(
      context: context,
      builder: (_) =>
          const AddUserDialog(),
    );

    if (result == true) {
      _tableKey.currentState?.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.all(24),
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
                padding:
                    const EdgeInsets.all(
                  16,
                ),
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