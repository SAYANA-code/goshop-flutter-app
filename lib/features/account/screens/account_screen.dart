import 'package:flutter/material.dart';
import 'package:flutter_application/constants/global_variable.dart';
import 'package:flutter_application/features/account/widgets/below_app_bar.dart';
import 'package:flutter_application/features/account/widgets/orders.dart';
import 'package:flutter_application/features/account/widgets/top_buttons.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GlobalVariable.greyBackgroundCOlor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: GlobalVariable.appBarGradient,
            ),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Logo + name
              Row(
                children: [
                  Image.asset(
                    'assets/images/logo_shopping_app.png',
                    width: 34,
                    height: 34,
                    color: Colors.black87,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'GoShop',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined,
                        color: Colors.black87),
                    onPressed: () {},
                    tooltip: 'Notifications',
                  ),
                  IconButton(
                    icon: const Icon(Icons.search, color: Colors.black87),
                    onPressed: () {},
                    tooltip: 'Search',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const BelowAppBar(),
            const SizedBox(height: 10),
            const TopButtons(),
            const SizedBox(height: 20),
            const Orders(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
