import 'package:flutter/material.dart';
import 'package:flutter_application/common/widgets/skeleton_loader.dart';
import 'package:flutter_application/constants/global_variable.dart';
import 'package:flutter_application/features/home/widgets/address_box.dart';
import 'package:flutter_application/features/product_details/screens/product_details_screen.dart';
import 'package:flutter_application/features/search/services/search_services.dart';
import 'package:flutter_application/features/search/widgets/searched_product.dart';
import 'package:flutter_application/models/product.dart';

class SearchScreen extends StatefulWidget {
  static const String routeName = '/search-screen';
  final String searchQuery;
  const SearchScreen({super.key, required this.searchQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Product>? products;
  final SearchServices searchServices = SearchServices();
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.searchQuery);
    fetchSearchedProduct();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void navigateToSearchScreen(String query) {
    if (query.trim().isEmpty) return;
    Navigator.pushNamed(context, SearchScreen.routeName, arguments: query);
  }

  Future<void> fetchSearchedProduct() async {
    final result = await searchServices.fetchSearchedProduct(
        context: context, searchQuery: widget.searchQuery);
    if (mounted) setState(() => products = result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GlobalVariable.greyBackgroundCOlor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          flexibleSpace: Container(
            decoration:
                const BoxDecoration(gradient: GlobalVariable.appBarGradient),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.black87, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Container(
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
              autofocus: false,
              onFieldSubmitted: navigateToSearchScreen,
              decoration: InputDecoration(
                prefixIcon:
                    const Icon(Icons.search, color: Colors.black45, size: 20),
                hintText: 'Search GoShop...',
                hintStyle:
                    const TextStyle(color: Colors.black38, fontSize: 13),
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
      ),
      body: Column(
        children: [
          const AddressBox(),
          if (products == null)
            // Skeleton list while fetching
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: 5,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, __) => Container(
                  height: 110,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const ClipRRect(
                        borderRadius: BorderRadius.horizontal(
                            left: Radius.circular(10)),
                        child: SkeletonBox(height: 110, width: 110),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            SkeletonBox(height: 14, width: 200),
                            SizedBox(height: 8),
                            SkeletonBox(height: 12, width: 130),
                            SizedBox(height: 8),
                            SkeletonBox(height: 16, width: 80),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                  ),
                ),
              ),
            )
          else if (products!.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off_rounded,
                        size: 64,
                        color: Colors.black.withValues(alpha: 0.15)),
                    const SizedBox(height: 14),
                    Text(
                      'No results for "${widget.searchQuery}"',
                      style: const TextStyle(
                          fontSize: 15, color: Colors.black45),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            // Results header
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Row(
                children: [
                  Text(
                    '${products!.length} results for ',
                    style: const TextStyle(
                        fontSize: 13, color: Colors.black54),
                  ),
                  Text(
                    '"${widget.searchQuery}"',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                itemCount: products!.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => Navigator.pushNamed(
                      context,
                      ProductDetailsScreen.routeName,
                      arguments: products![index],
                    ),
                    child: SearchedProduct(product: products![index]),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
