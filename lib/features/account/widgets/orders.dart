import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_application/common/widgets/skeleton_loader.dart';
import 'package:flutter_application/constants/global_variable.dart';
import 'package:flutter_application/features/account/services/account_services.dart';
import 'package:flutter_application/features/account/widgets/single_product.dart';
import 'package:flutter_application/features/order_detail/screens/order_detail.dart';
import 'package:flutter_application/models/order.dart';

class Orders extends StatefulWidget {
  const Orders({super.key});

  @override
  State<Orders> createState() => _OrdersState();
}

class _OrdersState extends State<Orders> {
  List<Order>? orders;
  final AccountServices accountServices = AccountServices();

  @override
  void initState() {
    super.initState();
    developer.log('🚀 [OrdersWidget] initState — fetching orders',
        name: 'OrdersWidget');
    fetchOrders();
  }

  void fetchOrders() async {
    orders = await accountServices.fetchMyOrders(context: context);
    developer.log(
        '📋 [OrdersWidget] fetchOrders done — ${orders?.length ?? 0} orders',
        name: 'OrdersWidget');
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Loading skeleton
    if (orders == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15, bottom: 12),
            child: const SkeletonBox(height: 18, width: 120),
          ),
          const SkeletonOrderRow(),
        ],
      );
    }

    // Empty state
    if (orders!.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.shopping_bag_outlined,
                  size: 60, color: Colors.grey[300]),
              const SizedBox(height: 12),
              Text(
                'No orders placed yet',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Your Orders',
                style:
                    TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              Text(
                'See all',
                style: TextStyle(
                    color: GlobalVariable.selectedNavBarColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 170,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 10),
            itemCount: orders!.length,
            itemBuilder: (context, index) {
              final order = orders![index];
              if (order.products.isEmpty ||
                  order.products[0].images.isEmpty) {
                return const SizedBox.shrink();
              }
              return GestureDetector(
                onTap: () {
                  developer.log(
                      '👆 [OrdersWidget] Tapped order $index (id=${order.id})',
                      name: 'OrdersWidget');
                  Navigator.pushNamed(
                    context,
                    OrderDetailScreen.routeName,
                    arguments: order,
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SingleProduct(image: order.products[0].images[0]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
