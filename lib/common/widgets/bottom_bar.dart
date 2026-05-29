import 'package:flutter/material.dart';
import 'package:flutter_application/constants/global_variable.dart';
import 'package:badges/badges.dart' as badges;
import 'package:flutter_application/features/account/screens/account_screen.dart';
import 'package:flutter_application/features/cart/screens/cart_screen.dart';
import 'package:flutter_application/features/home/screens/home_screen.dart';
import 'package:flutter_application/provider/user_provider.dart';
import 'package:provider/provider.dart';

class BottomBar extends StatefulWidget {
  static const String routeName = '/actual-home';
  const BottomBar({super.key});

  @override
  State<BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends State<BottomBar> {
  int _page = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    AccountScreen(),
    CartScreen(),
  ];

  void updatePage(int page) => setState(() => _page = page);

  @override
  Widget build(BuildContext context) {
    final cartLen = context.watch<UserProvider>().user.cart.length;

    return Scaffold(
      body: IndexedStack(index: _page, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _page,
          selectedItemColor: GlobalVariable.selectedNavBarColor,
          unselectedItemColor: Colors.black45,
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(
              fontSize: 11, fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          onTap: updatePage,
          items: [
            // Home
            BottomNavigationBarItem(
              icon: _NavIcon(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                isSelected: _page == 0,
              ),
              label: 'Home',
            ),
            // Account
            BottomNavigationBarItem(
              icon: _NavIcon(
                icon: Icons.person_outline,
                selectedIcon: Icons.person_rounded,
                isSelected: _page == 1,
              ),
              label: 'Account',
            ),
            // Cart
            BottomNavigationBarItem(
              icon: badges.Badge(
                badgeContent: Text(
                  cartLen.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                showBadge: cartLen > 0,
                badgeStyle: badges.BadgeStyle(
                  badgeColor: GlobalVariable.secondaryColor,
                  elevation: 0,
                  padding: const EdgeInsets.all(5),
                ),
                child: _NavIcon(
                  icon: Icons.shopping_cart_outlined,
                  selectedIcon: Icons.shopping_cart_rounded,
                  isSelected: _page == 2,
                ),
              ),
              label: 'Cart',
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final bool isSelected;

  const _NavIcon({
    required this.icon,
    required this.selectedIcon,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Icon(
        isSelected ? selectedIcon : icon,
        key: ValueKey(isSelected),
        size: 26,
      ),
    );
  }
}
