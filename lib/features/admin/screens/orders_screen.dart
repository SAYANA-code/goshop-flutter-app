import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_application/common/widgets/skeleton_loader.dart';
import 'package:flutter_application/features/account/widgets/single_product.dart';
import 'package:flutter_application/features/admin/sevices/admin_services.dart';
import 'package:flutter_application/features/order_detail/screens/order_detail.dart';
import 'package:flutter_application/models/order.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List<Order>? orders;
  final AdminServices adminServices = AdminServices();

  @override
  void initState() {
    super.initState();
    developer.log('🚀 [AdminOrdersScreen] initState — fetching orders',
        name: 'OrdersScreen');
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    developer.log('🔄 [AdminOrdersScreen] fetchOrders started',
        name: 'OrdersScreen');
    final result = await adminServices.fetchAllOrders(context);
    developer.log(
        '📋 [AdminOrdersScreen] fetchOrders done — ${result.length} order(s)',
        name: 'OrdersScreen');
    if (mounted) setState(() => orders = result);
  }

  @override
  Widget build(BuildContext context) {
    // Skeleton while loading
    if (orders == null) {
      return const Padding(
        padding: EdgeInsets.all(10),
        child: SkeletonProductGrid(itemCount: 4),
      );
    }

    // Empty state
    if (orders!.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag_outlined,
                size: 64, color: Colors.black26),
            SizedBox(height: 14),
            Text(
              'No orders yet',
              style: TextStyle(
                  fontSize: 16,
                  color: Colors.black45,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: orders!.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        final orderData = orders![index];

        if (orderData.products.isEmpty ||
            orderData.products[0].images.isEmpty) {
          return const SizedBox.shrink();
        }

        // Status badge color
        final statusColors = [
          Colors.orange,
          Colors.blue,
          const Color(0xFF1DC9C0),
          Colors.green,
        ];
        final status = orderData.status.clamp(0, 3);
        final statusLabels = ['Pending', 'Processing', 'Shipped', 'Delivered'];

        return GestureDetector(
          onTap: () {
            developer.log(
                '👆 [AdminOrdersScreen] Tapped order $index (id=${orderData.id})',
                name: 'OrdersScreen');
            Navigator.pushNamed(
              context,
              OrderDetailScreen.routeName,
              arguments: orderData,
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(10)),
                  child: SizedBox(
                    height: 120,
                    width: double.infinity,
                    child:
                        SingleProduct(image: orderData.products[0].images[0]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColors[status].withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusLabels[status],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: statusColors[status],
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.chevron_right_rounded,
                          size: 18, color: Colors.black26),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
