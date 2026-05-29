import 'package:flutter/material.dart';
import 'package:flutter_application/common/widgets/bottom_bar.dart';
import 'package:flutter_application/features/address/screens/address_screen.dart';
import 'package:flutter_application/features/admin/screens/add_product_screen.dart';
import 'package:flutter_application/features/auth/screens/auth_screen.dart';
import 'package:flutter_application/features/home/screens/category_deals_screen.dart';
import 'package:flutter_application/features/home/screens/home_screen.dart';
import 'package:flutter_application/features/order_detail/screens/order_detail.dart';
import 'package:flutter_application/features/product_details/screens/product_details_screen.dart';
import 'package:flutter_application/features/search/screens/search_screen.dart';
import 'package:flutter_application/models/order.dart';
import 'package:flutter_application/models/product.dart';

Route<dynamic> generateRoute(RouteSettings routeSettings) {
  switch (routeSettings.name) {
    case AuthScreen.routeName:
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const AuthScreen(),
      );

    case HomeScreen.routeName:
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const HomeScreen(),
      );

      case OrderDetailScreen.routeName:
      var order =routeSettings.arguments as Order;
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => OrderDetailScreen(order: order),
      );
    
    case AddressScreen.routeName:
    var totalAmount = routeSettings.arguments as String;
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => AddressScreen(totalAmount: totalAmount),
      );

    case ProductDetailsScreen.routeName:
    var product = routeSettings.arguments as Product;
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => ProductDetailsScreen(product: product),
      );

    case SearchScreen.routeName:
    var searchQuery = routeSettings.arguments as String;
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => SearchScreen(searchQuery: searchQuery),
      ); 
    
    case CategoryDealsScreen.routeName:
    var category = routeSettings.arguments as String;
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => CategoryDealsScreen(category: category,),
      ); 
    
    case AddProductScreen.routeName:
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const AddProductScreen(),
      );

    case BottomBar.routeName:
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const BottomBar(),
      );

    default:
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) =>
            Scaffold(body: Center(child: Text("Screen don't exist!"))),
      );
  }
}
