import 'package:flutter/material.dart';

import '../../../models/app_user.dart';

import '../../../repositories/user_repository.dart';

class UsersTable extends StatefulWidget {
  const UsersTable({
    super.key,
  });

  @override
  State<UsersTable> createState() =>
      UsersTableState();
}

class UsersTableState
    extends State<UsersTable> {
  final UserRepository _repository =
      UserRepository.instance;

  bool _loading = true;

  List<AppUser> _users = [];

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    final users =
        await _repository.getAllUsers();

    if (!mounted) return;

    setState(() {
      _users = users;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child:
            CircularProgressIndicator(),
      );
    }

    if (_users.isEmpty) {
      return const Center(
        child: Text(
          'No users found.',
        ),
      );
    }

    return SingleChildScrollView(
      child: DataTable(
        columnSpacing: 30,
        columns: const [
          DataColumn(
            label: Text('Code'),
          ),
          DataColumn(
            label: Text('Full Name'),
          ),
          DataColumn(
            label: Text('Username'),
          ),
          DataColumn(
            label: Text('Role'),
          ),
          DataColumn(
            label: Text('Status'),
          ),
        ],
        rows: _users.map((user) {
          return DataRow(
            cells: [
              DataCell(
                Text(user.userCode),
              ),
              DataCell(
                Text(user.fullName),
              ),
              DataCell(
                Text(user.username),
              ),
              DataCell(
                Text(user.role),
              ),
              DataCell(
                Chip(
                  label: Text(
                    user.isActive
                        ? 'Active'
                        : 'Disabled',
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}