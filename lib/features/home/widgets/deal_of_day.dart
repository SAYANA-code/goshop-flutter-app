import 'package:flutter/material.dart';
import 'package:flutter_application/common/widgets/skeleton_loader.dart';
import 'package:flutter_application/features/home/services/home_service.dart';
import 'package:flutter_application/features/product_details/screens/product_details_screen.dart';
import 'package:flutter_application/models/product.dart';

class DealOfDay extends StatefulWidget {
  const DealOfDay({super.key});

  @override
  State<DealOfDay> createState() => _DealOfDayState();
}

class _DealOfDayState extends State<DealOfDay> {
  Product? product;
  bool _loaded = false;
  final HomeService homeService = HomeService();

  @override
  void initState() {
    super.initState();
    fetchDealOfDay();
  }

  void fetchDealOfDay() async {
    product = await homeService.fetchDealOfDay(context: context);
    if (mounted) setState(() => _loaded = true);
  }

  void navigateToDetailScreen() {
    if (product == null) return;
    Navigator.pushNamed(
      context,
      ProductDetailsScreen.routeName,
      arguments: product,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Still loading
    if (!_loaded) return const SkeletonDealCard();

    // No deal product
    if (product == null || product!.name.isEmpty) return const SizedBox();

    return GestureDetector(
      onTap: navigateToDetailScreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            alignment: Alignment.topLeft,
            padding: const EdgeInsets.only(left: 12, top: 16, bottom: 8),
            child: const Text(
              'Deal of the Day',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ),
          // Main product image
          Image.network(
            product!.images[0],
            height: 235,
            width: double.infinity,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return Container(
                height: 235,
                color: const Color(0xFFF5F5F5),
                child: const Center(
                  child: CircularProgressIndicator(
                      color: Color(0xFF1DC9C0), strokeWidth: 2),
                ),
              );
            },
            errorBuilder: (context, error, stack) => Container(
              height: 235,
              color: const Color(0xFFF5F5F5),
              child: const Center(
                child: Icon(Icons.image_not_supported_outlined,
                    size: 50, color: Colors.black26),
              ),
            ),
          ),
          // Price — use real data
          Container(
            alignment: Alignment.topLeft,
            padding: const EdgeInsets.only(left: 15, top: 10),
            child: Text(
              '\$${product!.price.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1DC9C0),
              ),
            ),
          ),
          // Product name — use real data
          Container(
            alignment: Alignment.topLeft,
            padding: const EdgeInsets.only(left: 15, top: 4, right: 40),
            child: Text(
              product!.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
          // Thumbnail row
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: product!.images
                  .map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(
                          e,
                          fit: BoxFit.cover,
                          width: 80,
                          height: 80,
                          errorBuilder: (context, error, stack) => Container(
                            width: 80,
                            height: 80,
                            color: const Color(0xFFF5F5F5),
                            child: const Icon(Icons.broken_image_outlined,
                                color: Colors.black26),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          // See all
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 15),
            alignment: Alignment.topLeft,
            child: const Text(
              'See all deals',
              style: TextStyle(
                color: Color(0xFF1DC9C0),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
