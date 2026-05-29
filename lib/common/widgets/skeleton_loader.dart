import 'package:flutter/material.dart';

/// A single shimmer block — drop-in replacement for loading skeletons.
/// Usage:
///   SkeletonBox(height: 120, width: double.infinity)
///   SkeletonBox(height: 14, width: 120, borderRadius: 4)
class SkeletonBox extends StatefulWidget {
  final double height;
  final double width;
  final double borderRadius;

  const SkeletonBox({
    super.key,
    required this.height,
    this.width = double.infinity,
    this.borderRadius = 8,
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          gradient: LinearGradient(
            begin: Alignment(_anim.value - 1, 0),
            end: Alignment(_anim.value + 1, 0),
            colors: const [
              Color(0xFFE8E8E8),
              Color(0xFFF5F5F5),
              Color(0xFFE8E8E8),
            ],
          ),
        ),
      ),
    );
  }
}

/// A 2-column product skeleton grid. Pass [itemCount] (default 6).
class SkeletonProductGrid extends StatelessWidget {
  final int itemCount;
  const SkeletonProductGrid({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.8,
      ),
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(height: 130),
            const SizedBox(height: 8),
            const SkeletonBox(height: 12, width: 120),
            const SizedBox(height: 6),
            const SkeletonBox(height: 10, width: 80),
          ],
        ),
      ),
    );
  }
}

/// A horizontal row of skeleton order cards.
class SkeletonOrderRow extends StatelessWidget {
  final int itemCount;
  const SkeletonOrderRow({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: itemCount,
        itemBuilder: (_, __) => Padding(
          padding: const EdgeInsets.only(left: 10),
          child: SkeletonBox(
            height: 150,
            width: 140,
            borderRadius: 8,
          ),
        ),
      ),
    );
  }
}

/// A skeleton that mimics the DealOfDay card.
class SkeletonDealCard extends StatelessWidget {
  const SkeletonDealCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        SizedBox(height: 12),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: SkeletonBox(height: 20, width: 160),
        ),
        SizedBox(height: 10),
        SkeletonBox(height: 235),
        SizedBox(height: 10),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 15),
          child: SkeletonBox(height: 16, width: 80),
        ),
        SizedBox(height: 6),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 15),
          child: SkeletonBox(height: 14, width: 200),
        ),
      ],
    );
  }
}
