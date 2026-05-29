import 'package:flutter/material.dart';
import 'package:flutter_application/features/account/services/account_services.dart';
import 'package:flutter_application/features/account/widgets/account_button.dart';
import 'package:flutter_application/provider/user_provider.dart';
import 'package:provider/provider.dart';

class TopButtons extends StatefulWidget {
  const TopButtons({super.key});

  @override
  State<TopButtons> createState() => _TopButtonsState();
}

class _TopButtonsState extends State<TopButtons> {
  AccountServices accountServices = AccountServices();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            AccountButton(text: 'Your Orders', onTap: () {}),
            AccountButton(text: 'Turn Seller', onTap: () {}),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            AccountButton(
              text: 'Log Out',
              onTap: () {
                final userProvider =
                    Provider.of<UserProvider>(context, listen: false);
                accountServices.logOut(context, userProvider);
              },
            ),
            AccountButton(text: 'Your Wish List', onTap: () {}),
          ],
        ),
      ],
    );
  }
}
