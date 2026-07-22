import 'package:flutter/material.dart';

import '../../../core/services/session_service.dart';

class DashboardSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onLogout;

  const DashboardSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.onLogout,
  });


  @override
  Widget build(BuildContext context) {

    final isAdmin =
        SessionService.instance.isAdmin;


    return Container(
      width: 240,
      color: const Color(0xFF1565C0),

      child: SafeArea(
        child: Column(
          children: [


            Container(
              width: double.infinity,
              color: Colors.white,

              padding:
                  const EdgeInsets.symmetric(
                vertical: 20,
                horizontal: 16,
              ),

              child: Center(
                child: Image.asset(
                  'assets/images/logo_icon.png',
                  height: 90,
                  fit: BoxFit.contain,
                ),
              ),
            ),


            const SizedBox(
              height: 20,
            ),



            Expanded(
              child: ListView(
                children: [


                  _item(
                    Icons.dashboard,
                    "Dashboard",
                    0,
                  ),


                  _item(
                    Icons.people,
                    "Customers",
                    1,
                  ),


                  _item(
                    Icons.account_balance_wallet,
                    "Debts",
                    2,
                  ),


                  _item(
                    Icons.payments,
                    "Payments",
                    3,
                  ),


                  _item(
                    Icons.receipt_long,
                    "Statements",
                    4,
                  ),


                  _item(
                    Icons.bar_chart,
                    "Reports",
                    5,
                  ),



                  if (isAdmin)
                    _item(
                      Icons.person,
                      "Users",
                      6,
                    ),



                  _item(
                    Icons.settings,
                    "Settings",
                    7,
                  ),

                ],
              ),
            ),



            const Divider(
              color: Colors.white54,
              height: 1,
            ),



            ListTile(
              leading:
                  const Icon(
                    Icons.logout,
                    color: Colors.white,
                  ),

              title:
                  const Text(
                    "Logout",
                    style:
                        TextStyle(
                      color:
                          Colors.white,
                    ),
                  ),

              onTap:
                  onLogout,
            ),



            const SizedBox(
              height: 15,
            ),

          ],
        ),
      ),
    );
  }



  Widget _item(
    IconData icon,
    String title,
    int index,
  ) {

    final selected =
        index == selectedIndex;


    return ListTile(

      selected:
          selected,

      selectedTileColor:
          Colors.white24,


      leading:
          Icon(
            icon,
            color:
                Colors.white,
          ),


      title:
          Text(
            title,

            style:
                const TextStyle(
              color:
                  Colors.white,
            ),
          ),


      onTap:
          () => onSelected(index),

    );
  }
}