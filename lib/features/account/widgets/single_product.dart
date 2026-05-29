import 'package:flutter/material.dart';

class SingleProduct extends StatelessWidget {
  final String image;
  const SingleProduct({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      width: 150,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          image,
          fit: BoxFit.contain,
          width: 150,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(
              child: CircularProgressIndicator(
                  color: Color(0xFF1DC9C0), strokeWidth: 2),
            );
          },
          errorBuilder: (context, error, stackTrace) => Container(
            color: const Color(0xFFF5F5F5),
            child: const Center(
              child: Icon(Icons.image_not_supported_outlined,
                  size: 36, color: Colors.black26),
            ),
          ),
        ),
      ),
    );
  }
}
