import 'package:flutter/material.dart';
import 'package:flutter_application/common/widgets/loader.dart';
import 'package:flutter_application/features/admin/models/sales.dart';
import 'package:flutter_application/features/admin/sevices/admin_services.dart';
import 'package:flutter_application/features/admin/widgets/category_product_chart.dart';

class AnaltyicsScreen extends StatefulWidget {
  const AnaltyicsScreen({super.key});

  @override
  State<AnaltyicsScreen> createState() => _AnaltyicsScreenState();
}

class _AnaltyicsScreenState extends State<AnaltyicsScreen>
    with SingleTickerProviderStateMixin {
  final AdminServices _adminServices = AdminServices();
  int? totalSale;
  List<Sales>? earnings;
  bool _hasError = false;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  // App theme — from GlobalVariable
  static const Color _primary = Color(0xFF1DC9C0);
  static const Color _bg = Color(0xFFEBECEE);
  static const Color _cardBg = Colors.white;

  static const List<Color> _categoryColors = [
    Color(0xFF1DC9C0), // primary teal
    Color(0xFFFF9900), // secondary orange
    Color(0xFF0097A7), // dark cyan
    Color(0xFF26A69A), // teal 400
    Color(0xFF80CBC4), // teal 200
  ];

  static const List<IconData> _categoryIcons = [
    Icons.phone_android,
    Icons.shopping_basket,
    Icons.electrical_services,
    Icons.menu_book,
    Icons.checkroom,
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _loadEarnings();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadEarnings() async {
    setState(() => _hasError = false);
    try {
      final data = await _adminServices.getEarnings(context);
      if (!mounted) return;
      setState(() {
        totalSale = data['totalEarning'] as int? ?? 0;
        earnings = data['sales'] as List<Sales>?;
      });
      _fadeController.forward(from: 0);
    } catch (_) {
      if (!mounted) return;
      setState(() => _hasError = true);
    }
  }

  // ─────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_hasError) return _buildError();
    if (totalSale == null || earnings == null) return const Loader();

    return FadeTransition(
      opacity: _fadeAnim,
      child: Container(
        color: _bg,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ───────────────────────────────────
              _buildHeader(),
              const SizedBox(height: 16),

              // ── Total Revenue Card ────────────────────────
              _buildTotalCard(),
              const SizedBox(height: 20),

              // ── Chart ─────────────────────────────────────
              _sectionLabel('Category Breakdown'),
              const SizedBox(height: 10),
              _buildChartCard(),
              const SizedBox(height: 20),

              // ── Category tiles ────────────────────────────
              _sectionLabel('Revenue by Category'),
              const SizedBox(height: 10),
              _buildCategoryList(),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Header ──────────────────────────────────────────────
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Analytics',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Sales overview',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ],
        ),
        // Refresh button styled like the app's teal accent
        InkWell(
          onTap: () {
            setState(() {
              totalSale = null;
              earnings = null;
            });
            _loadEarnings();
          },
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.07),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.refresh_rounded, color: _primary, size: 22),
          ),
        ),
      ],
    );
  }

  // ─── Total Revenue Card ───────────────────────────────────
  Widget _buildTotalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1DC9C0),
            Color(0xFF7DDDD8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.attach_money_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Revenue',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '\$${_formatCurrency(totalSale!.toDouble())}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.show_chart_rounded,
                        color: Colors.white, size: 13),
                    SizedBox(width: 4),
                    Text(
                      'All time earnings',
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Chart Card ───────────────────────────────────────────
  Widget _buildChartCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 10),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Legend
          Wrap(
            spacing: 12,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: List.generate(earnings!.length, (i) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _categoryColors[i % _categoryColors.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    earnings![i].label,
                    style: const TextStyle(
                        color: Colors.black54, fontSize: 10),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: CategoryProductChart(salesData: earnings!),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tap a bar for details',
            style: TextStyle(color: Colors.black26, fontSize: 10),
          ),
        ],
      ),
    );
  }

  // ─── Category List ────────────────────────────────────────
  Widget _buildCategoryList() {
    final total =
        earnings!.fold<double>(0, (sum, s) => sum + s.earning);

    return Column(
      children: List.generate(earnings!.length, (i) {
        final s = earnings![i];
        final pct =
            total == 0 ? 0.0 : (s.earning / total).clamp(0.0, 1.0);
        final color = _categoryColors[i % _categoryColors.length];

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(14),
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
              Row(
                children: [
                  // Icon chip
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _categoryIcons[i % _categoryIcons.length],
                      color: color,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.label,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${(pct * 100).toStringAsFixed(1)}% of total',
                          style: const TextStyle(
                            color: Colors.black45,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '\$${_formatCurrency(s.earning)}',
                    style: TextStyle(
                      color: color,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 5,
                  backgroundColor: color.withValues(alpha: 0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  // ─── Error State ──────────────────────────────────────────
  Widget _buildError() {
    return Container(
      color: _bg,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded,
                color: Colors.black38, size: 54),
            const SizedBox(height: 14),
            const Text(
              'Failed to load analytics',
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () {
                setState(() => _hasError = false);
                _loadEarnings();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────
  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.black87,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    );
  }

  String _formatCurrency(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(2)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(2);
  }
}