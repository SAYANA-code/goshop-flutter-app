import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application/features/admin/models/sales.dart';

class CategoryProductChart extends StatefulWidget {
  final List<Sales> salesData;

  const CategoryProductChart({super.key, required this.salesData});

  @override
  State<CategoryProductChart> createState() => _CategoryProductChartState();
}

class _CategoryProductChartState extends State<CategoryProductChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _animation;
  int? _touchedIndex;

  // App-theme colour palette — teal primary + complementary accents
  static const List<Color> _barColors = [
    Color(0xFF1DC9C0), // Mobiles   — primary teal
    Color(0xFFFF9900), // Essentials — secondary orange
    Color(0xFF0097A7), // Appliances — dark cyan
    Color(0xFF26A69A), // Books      — teal 400
    Color(0xFF80CBC4), // Fashion    — teal 200
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  double get _maxY {
    final max = widget.salesData.fold<double>(
      0,
      (prev, s) => s.earning > prev ? s.earning : prev,
    );
    return max == 0 ? 100 : max * 1.3;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return BarChart(
          BarChartData(
            maxY: _maxY,
            minY: 0,
            barTouchData: BarTouchData(
              enabled: true,
              touchCallback: (event, response) {
                setState(() {
                  if (response == null || response.spot == null) {
                    _touchedIndex = null;
                  } else {
                    _touchedIndex = response.spot!.touchedBarGroupIndex;
                  }
                });
              },
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => Colors.white,
                tooltipBorderRadius: BorderRadius.circular(8),
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  final s = widget.salesData[groupIndex];
                  final color = _barColors[groupIndex % _barColors.length];
                  return BarTooltipItem(
                    '${s.label}\n',
                    const TextStyle(
                      color: Colors.black54,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    children: [
                      TextSpan(
                        text: '\$${s.earning.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: color,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 52,
                  getTitlesWidget: (value, meta) {
                    if (value == 0) return const SizedBox.shrink();
                    return Text(
                      '\$${_compactNum(value)}',
                      style: const TextStyle(
                        color: Colors.black45,
                        fontSize: 10,
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36,
                  getTitlesWidget: (value, meta) {
                    final idx = value.toInt();
                    if (idx < 0 || idx >= widget.salesData.length) {
                      return const SizedBox.shrink();
                    }
                    final label = widget.salesData[idx].label;
                    final isTouched = idx == _touchedIndex;
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: isTouched
                              ? _barColors[idx % _barColors.length]
                              : Colors.black54,
                          fontSize: 10,
                          fontWeight: isTouched
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: _maxY / 4,
              getDrawingHorizontalLine: (value) => const FlLine(
                color: Color(0xFFEBECEE),
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(
              show: true,
              border: const Border(
                bottom: BorderSide(color: Color(0xFFEBECEE), width: 1),
                left: BorderSide(color: Color(0xFFEBECEE), width: 1),
              ),
            ),
            barGroups: widget.salesData.asMap().entries.map((entry) {
              final idx = entry.key;
              final s = entry.value;
              final isTouched = idx == _touchedIndex;
              final color = _barColors[idx % _barColors.length];

              return BarChartGroupData(
                x: idx,
                barRods: [
                  BarChartRodData(
                    toY: s.earning * _animation.value,
                    width: isTouched ? 22 : 18,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6),
                    ),
                    gradient: LinearGradient(
                      colors: [
                        color.withValues(alpha: 0.45),
                        color,
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: _maxY,
                      color: const Color(0xFFF5F5F5),
                    ),
                  ),
                ],
                showingTooltipIndicators: isTouched ? [0] : [],
              );
            }).toList(),
          ),
        );
      },
    );
  }

  String _compactNum(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
  }
}