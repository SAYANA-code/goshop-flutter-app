import 'package:flutter/material.dart';
import 'package:flutter_application/constants/global_variable.dart';
import 'package:flutter_application/features/home/widgets/address_box.dart';
import 'package:flutter_application/features/home/widgets/carousel_image.dart';
import 'package:flutter_application/features/home/widgets/deal_of_day.dart';
import 'package:flutter_application/features/home/widgets/top_categories.dart';
import 'package:flutter_application/features/search/screens/search_screen.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = '/home';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: GlobalVariable.appBarGradient,
            ),
          ),
          title: Row(
            children: [
              // GoShop Logo
              Image.asset(
                'assets/images/logo_shopping_app.png',
                height: 38,
                width: 38,
                color: Colors.black87,
              ),
              const SizedBox(width: 8),
              // Search bar
              Expanded(
                child: Container(
                  height: 42,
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
                      prefixIcon: GestureDetector(
                        onTap: () =>
                            navigateToSearchScreen(_searchCtrl.text),
                        child: const Icon(Icons.search,
                            color: Colors.black54, size: 22),
                      ),
                      hintText: 'Search GoShop...',
                      hintStyle: const TextStyle(
                        color: Colors.black38,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Mic icon
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.mic_rounded,
                    color: Colors.black87, size: 22),
              ),
            ],
          ),
        ),
      ),
      body: const SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Column(
          children: [
            AddressBox(),
            SizedBox(height: 8),
            TopCategories(),
            SizedBox(height: 8),
            CarouselImage(),
            DealOfDay(),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
