import 'package:flutter/material.dart';

import '../../../core/services/backup_service.dart';
import '../../../core/services/session_service.dart';

import '../../../models/business.dart';

import '../../../repositories/business_repository.dart';

import '../../auth/screens/login_screen.dart';

import '../dialogs/change_password_dialog.dart';
import '../dialogs/edit_business_dialog.dart';

import '../widgets/settings_card.dart';


class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
  });

  @override
  State<SettingsScreen> createState() =>
      _SettingsScreenState();
}


class _SettingsScreenState
    extends State<SettingsScreen> {

  Business? _business;

  bool _loading = true;


  @override
  void initState() {
    super.initState();
    _loadBusiness();
  }


  Future<void> _loadBusiness() async {

    final business =
        await BusinessRepository.instance
            .getBusiness();

    if (!mounted) return;

    setState(() {
      _business = business;
      _loading = false;
    });
  }


  Future<void> _editBusiness() async {

    if (_business == null) return;

    final result =
        await showDialog<bool>(
      context: context,
      builder: (_) =>
          EditBusinessDialog(
        business: _business!,
      ),
    );


    if (result == true) {
      await _loadBusiness();
    }
  }


  Future<void> _changePassword() async {

    await showDialog(
      context: context,
      builder: (_) =>
          const ChangePasswordDialog(),
    );
  }


  Future<void> _backupDatabase() async {

    try {

      final result =
          await BackupService.instance
              .backupDatabase();


      if (!mounted) return;


      if (result) {

        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
              'Backup completed successfully.',
            ),
          ),
        );

      }

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Backup failed: $e',
          ),
        ),
      );
    }
  }



  Future<void> _restoreDatabase() async {

    final confirm =
        await showDialog<bool>(
      context: context,
      builder: (_) =>
          AlertDialog(
        title:
            const Text(
              'Restore Database',
            ),

        content:
            const Text(
              'This will replace the current database. '
              'Continue?',
            ),

        actions: [

          TextButton(
            onPressed: () {
              Navigator.pop(
                context,
                false,
              );
            },
            child:
                const Text(
                  'Cancel',
                ),
          ),


          ElevatedButton(
            onPressed: () {
              Navigator.pop(
                context,
                true,
              );
            },
            child:
                const Text(
                  'Restore',
                ),
          ),

        ],
      ),
    );


    if (confirm != true) {
      return;
    }


    try {

      final result =
          await BackupService.instance
              .restoreDatabase();


      if (!mounted) return;


      if (result) {

        SessionService.instance
            .logout();


        Navigator.pushAndRemoveUntil(
          context,

          MaterialPageRoute(
            builder: (_) =>
                const LoginScreen(),
          ),

          (route) => false,
        );
      }


    } catch (e) {

      if (!mounted) return;


      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Restore failed: $e',
          ),
        ),
      );
    }
  }



  @override
  Widget build(BuildContext context) {

    final user =
        SessionService.instance.currentUser;

    final isAdmin =
        SessionService.instance.isAdmin;


    if (_loading) {

      return const Center(
        child:
            CircularProgressIndicator(),
      );

    }


    return SingleChildScrollView(
      padding:
          const EdgeInsets.all(24),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          Text(
            'Settings',
            style:
                Theme.of(context)
                    .textTheme
                    .headlineMedium,
          ),

          const SizedBox(
            height: 30,
          ),


          if (isAdmin)
            SettingsCard(
              icon:
                  Icons.business,

              title:
                  'Business Information',

              child:
                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                                            Text(
                        'Business: ${_business?.businessName ?? ""}',
                      ),

                      Text(
                        'Owner: ${_business?.ownerName ?? ""}',
                      ),

                      Text(
                        'Phone: ${_business?.phone ?? ""}',
                      ),

                      Text(
                        'Address: ${_business?.address ?? ""}',
                      ),

                      Text(
                        'Currency: ${_business?.currency ?? ""}',
                      ),


                      const SizedBox(
                        height: 20,
                      ),


                      ElevatedButton.icon(
                        onPressed:
                            _editBusiness,

                        icon:
                            const Icon(
                              Icons.edit,
                            ),

                        label:
                            const Text(
                              'Edit Business',
                            ),
                      ),
                    ],
                  ),
            ),



          SettingsCard(
            icon:
                Icons.person,

            title:
                'Account',

            child:
                Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Text(
                      'User: ${user?.fullName ?? ""}',
                    ),

                    Text(
                      'Username: ${user?.username ?? ""}',
                    ),

                    Text(
                      'Role: ${user?.role ?? ""}',
                    ),


                    const SizedBox(
                      height: 20,
                    ),


                    ElevatedButton.icon(
                      onPressed:
                          _changePassword,

                      icon:
                          const Icon(
                            Icons.lock_reset,
                          ),

                      label:
                          const Text(
                            'Change Password',
                          ),
                    ),

                  ],
                ),
          ),



          if (isAdmin)
            SettingsCard(
              icon:
                  Icons.storage,

              title:
                  'Database',

              child:
                  Wrap(
                    spacing:
                        12,

                    runSpacing:
                        12,

                    children: [

                      ElevatedButton.icon(
                        onPressed:
                            _backupDatabase,

                        icon:
                            const Icon(
                              Icons.save,
                            ),

                        label:
                            const Text(
                              'Backup Database',
                            ),
                      ),


                      ElevatedButton.icon(
                        onPressed:
                            _restoreDatabase,

                        icon:
                            const Icon(
                              Icons.restore,
                            ),

                        label:
                            const Text(
                              'Restore Database',
                            ),
                      ),

                    ],
                  ),
            ),



          SettingsCard(
            icon:
                Icons.info,

            title:
                'About',

            child:
                const Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Text(
                      'DenBook Debt Management Software',
                      style:
                          TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                    ),

                    SizedBox(
                      height: 8,
                    ),

                    Text(
                      'Version 1.0',
                    ),

                    SizedBox(
                      height: 8,
                    ),

                    Text(
                      'Developed by Azztek Office Solutions',
                    ),

                    SizedBox(
                      height: 8,
                    ),

                    Text(
                      '© 2026',
                    ),

                  ],
                ),
          ),

        ],
      ),
    );
  }
}