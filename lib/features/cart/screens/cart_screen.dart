import 'package:flutter/material.dart';
import 'package:flutter_application/common/widgets/custom_button.dart';
import 'package:flutter_application/constants/global_variable.dart';
import 'package:flutter_application/features/address/screens/address_screen.dart';
import 'package:flutter_application/features/cart/widgets/cart_product.dart';
import 'package:flutter_application/features/cart/widgets/cart_subtotal.dart';
import 'package:flutter_application/features/home/widgets/address_box.dart';
import 'package:flutter_application/features/search/screens/search_screen.dart';
import 'package:flutter_application/provider/user_provider.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void navigateToSearchScreen(String query) {
    if (query.trim().isEmpty) return;
    Navigator.pushNamed(context, SearchScreen.routeName, arguments: query);
  }

  void navigateToAddress(int sum) {
    Navigator.pushNamed(
        context, AddressScreen.routeName, arguments: sum.toString());
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    int sum = 0;
    user.cart
        .map(
          (element) => sum +=
              (((element['quantity'] as num?) ?? 0) *
                      ((element['product']['price'] as num?) ?? 0))
                  .toInt(),
        )
        .toList();

    return Scaffold(
      backgroundColor: GlobalVariable.greyBackgroundCOlor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          flexibleSpace: Container(
            decoration:
                const BoxDecoration(gradient: GlobalVariable.appBarGradient),
          ),
          title: Row(
            children: [
              Image.asset(
                'assets/images/logo_shopping_app.png',
                height: 36,
                width: 36,
                color: Colors.black87,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextFormField(
                    controller: _searchCtrl,
                    textInputAction: TextInputAction.search,
                    onFieldSubmitted: navigateToSearchScreen,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search,
                          color: Colors.black45, size: 20),
                      hintText: 'Search GoShop...',
                      hintStyle: const TextStyle(
                          color: Colors.black38, fontSize: 13),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: user.cart.isEmpty
          ? _buildEmptyCart()
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AddressBox(),
                  const SizedBox(height: 8),
                  // Cart header
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    child: Text(
                      'My Cart (${user.cart.length})',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  // Cart items
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: user.cart.length,
                    itemBuilder: (context, index) =>
                        CartProduct(index: index),
                  ),
                  const SizedBox(height: 8),
                  // Summary card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Padding(
                            padding: EdgeInsets.fromLTRB(14, 14, 14, 0),
                            child: CartSubtotal(),
                          ),
                          const Divider(height: 20, thickness: 0.5),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                            child: CustomButton(
                              text:
                                  'Proceed to Buy (${user.cart.length} item${user.cart.length > 1 ? 's' : ''})',
                              onTap: () => navigateToAddress(sum),
                              backgroundColor: GlobalVariable.secondaryColor,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined,
              size: 80, color: Colors.black.withValues(alpha: 0.15)),
          const SizedBox(height: 16),
          const Text(
            'Your cart is empty',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black54),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add items to get started',
            style: TextStyle(color: Colors.black38, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
