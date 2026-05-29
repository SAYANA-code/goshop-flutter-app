import 'package:flutter/material.dart';
import 'package:flutter_application/common/widgets/stars.dart';
import 'package:flutter_application/models/product.dart';

class SearchedProduct extends StatelessWidget {
  final Product product;
  const SearchedProduct({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    double totalRating = 0;
    for (int i = 0; i < product.rating!.length; i++) {
      totalRating += product.rating![i].rating;
    }
    final avgRating =
        totalRating == 0 ? 0.0 : totalRating / product.rating!.length;

    return Container(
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(12)),
            child: Container(
              width: 115,
              height: 115,
              color: const Color(0xFFF8F8F8),
              child: Image.network(
                product.images[0],
                fit: BoxFit.contain,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF1DC9C0), strokeWidth: 2),
                  );
                },
                errorBuilder: (context, error, stack) => const Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.black26,
                    size: 36),
              ),
            ),
          ),
          // Details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Stars(rating: avgRating),
                  const SizedBox(height: 5),
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1DC9C0),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: const [
                      Icon(Icons.local_shipping_outlined,
                          size: 13, color: Color(0xFF1DC9C0)),
                      SizedBox(width: 4),
                      Text(
                        'FREE Shipping',
                        style: TextStyle(
                            fontSize: 11, color: Color(0xFF1DC9C0)),
                      ),
                      Spacer(),
                      Text(
                        'In Stock',
                        style: TextStyle(
                            fontSize: 11,
                            color: Colors.green,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
