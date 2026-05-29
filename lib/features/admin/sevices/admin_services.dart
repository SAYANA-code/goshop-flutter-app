import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application/constants/error_handling.dart';
import 'package:flutter_application/constants/global_variable.dart';
import 'package:flutter_application/constants/utils.dart';
import 'package:flutter_application/features/admin/models/sales.dart';
import 'package:flutter_application/models/order.dart';
import 'package:flutter_application/models/product.dart';
import 'package:flutter_application/provider/user_provider.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

class AdminServices {
  void sellProduct({
    required BuildContext context,
    required String name,
    required String description,
    required double price,
    required double quantity,
    required String category,
    required List<File> images,
    required VoidCallback onSuccess
  }) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    try {
      final cloudinary = CloudinaryPublic('dnnaj3yrw', 'sayana');
      List<String> imageUrls = [];

      for (int i = 0; i < images.length; i++) {
        CloudinaryResponse res = await cloudinary.uploadFile(
          CloudinaryFile.fromFile(images[i].path, folder: name),
        );
        imageUrls.add(res.secureUrl);

        Product product = Product(
          name: name,
          description: description,
          quantity: quantity,
          images: imageUrls,
          category: category,
          price: price,
        );

        http.Response resp = await http.post(
          Uri.parse('$uri/admin/add-product'),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'x-auth-token': userProvider.user.token,
          },
          body: product.toJson(),
        );

        httpErrorHandle(
          response: resp,
          context: context,
          onSuccess: () {
            showSnackBar(context, 'Product Added Successfull');
            Navigator.pop(context);
            onSuccess();
          },
        );
      }
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  //get all the products
  Future<List<Product>> fetchAllProduct(BuildContext context) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    List<Product> productList = [];
    try {
      http.Response res = await http.get(
        Uri.parse("$uri/admin/get-products"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': userProvider.user.token,
        },
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          for (int i = 0; i < jsonDecode(res.body).length; i++) {
            productList.add(Product.fromMap(jsonDecode(res.body)[i]));
          }
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
    return productList;
  }

  void deleteProduct({
    required BuildContext context,
    required Product product,
    required VoidCallback onSuccess,
  }) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    try {
      http.Response resp = await http.post(
        Uri.parse('$uri/admin/delete-product'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': userProvider.user.token,
        },
        body: jsonEncode({'id': product.id}),
      );

      httpErrorHandle(
        response: resp,
        context: context,
        onSuccess: () {
          onSuccess();
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  //fetch all orders
  Future<List<Order>> fetchAllOrders(BuildContext context) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    List<Order> orderList = [];

    try {
      final token = userProvider.user.token;
      final url = '$uri/admin/get-orders';

      developer.log('📦 [AdminOrders] Fetching all orders from: $url', name: 'AdminServices');
      developer.log(
        '🔑 [AdminOrders] Token: ${token.isEmpty ? "EMPTY — not logged in!" : "${token.substring(0, token.length.clamp(0, 20))}..."}',
        name: 'AdminServices',
      );

      if (token.isEmpty) {
        developer.log('❌ [AdminOrders] Aborting — token is empty.', name: 'AdminServices');
        showSnackBar(context, 'Session expired. Please log in again.');
        return orderList;
      }

      http.Response res = await http.get(
        Uri.parse(url),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token,
        },
      );

      developer.log('📡 [AdminOrders] Response status: ${res.statusCode}', name: 'AdminServices');
      developer.log('📄 [AdminOrders] Response body: ${res.body}', name: 'AdminServices');

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          final decoded = jsonDecode(res.body);
          developer.log('✅ [AdminOrders] API returned ${decoded.length} order(s)', name: 'AdminServices');

          for (int i = 0; i < decoded.length; i++) {
            try {
              final order = Order.fromMap(decoded[i]);
              orderList.add(order);
              developer.log('✅ [AdminOrders] Parsed order ${i + 1}/${decoded.length}: id=${order.id}', name: 'AdminServices');
            } catch (parseErr) {
              developer.log('❌ [AdminOrders] Failed to parse order at index $i: $parseErr', name: 'AdminServices');
              developer.log('❌ [AdminOrders] Raw data: ${decoded[i]}', name: 'AdminServices');
            }
          }

          developer.log('🎉 [AdminOrders] Loaded ${orderList.length} order(s) successfully', name: 'AdminServices');
        },
      );
    } catch (e, stackTrace) {
      developer.log('❌ [AdminOrders] Exception: $e', name: 'AdminServices', error: e, stackTrace: stackTrace);
      showSnackBar(context, e.toString());
    }
    return orderList;
  }

  void changeOrderStatus({
    required BuildContext context,
    required int status,
    required Order order,
    required VoidCallback onSuccess,
  }) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
 
    developer.log(
      '🔄 [ChangeStatus] Updating order ${order.id} → status: $status',
      name: 'AdminServices',
    );
 
    try {
      http.Response resp = await http.post(
        Uri.parse('$uri/admin/change-order-status'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': userProvider.user.token,
        },
        body: jsonEncode({'id': order.id, 'status': status}),
      );
 
      developer.log(
        '📡 [ChangeStatus] Response: ${resp.statusCode} — ${resp.body}',
        name: 'AdminServices',
      );
 
      httpErrorHandle(
        response: resp,
        context: context,
        onSuccess: () {
          developer.log(
            '✅ [ChangeStatus] Order ${order.id} status updated to $status successfully.',
            name: 'AdminServices',
          );
          onSuccess();
        },
      );
    } catch (e, stackTrace) {
      developer.log(
        '❌ [ChangeStatus] Exception: $e',
        name: 'AdminServices',
        error: e,
        stackTrace: stackTrace,
      );
      showSnackBar(context, e.toString());
    }
  }

  Future<Map<String, dynamic>> getEarnings(BuildContext context) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    List<Sales> sales = [];
    int totalEarning=0;

    try {
      final token = userProvider.user.token;
      final url = '$uri/admin/analytics';

      developer.log('📦 [AdminOrders] Fetching all orders from: $url', name: 'AdminServices');
      developer.log(
        '🔑 [AdminOrders] Token: ${token.isEmpty ? "EMPTY — not logged in!" : "${token.substring(0, token.length.clamp(0, 20))}..."}',
        name: 'AdminServices',
      );

      if (token.isEmpty) {
        developer.log('❌ [AdminOrders] Aborting — token is empty.', name: 'AdminServices');
        showSnackBar(context, 'Session expired. Please log in again.');
        return {};
      }

      http.Response res = await http.get(
        Uri.parse(url),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token,
        },
      );

      developer.log('📡 [AdminOrders] Response status: ${res.statusCode}', name: 'AdminServices');
      developer.log('📄 [AdminOrders] Response body: ${res.body}', name: 'AdminServices');

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          final decoded = jsonDecode(res.body);
          developer.log('✅ [AdminAnalytics] Decoded: $decoded', name: 'AdminServices');

          // ✅ FIX: totalEarning can be null if server sent NaN (now fixed server-side too)
          totalEarning = (decoded['totalEarning'] as num?)?.toInt() ?? 0;
          developer.log('✅ [AdminAnalytics] totalEarning=$totalEarning', name: 'AdminServices');

          sales = [
            Sales('Mobiles', (decoded['mobileEarnings'] as num?)?.toDouble() ?? 0.0),
            Sales('Essentials', (decoded['essentialsEarnings'] as num?)?.toDouble() ?? 0.0),
            Sales('Appliances', (decoded['appliancesEarnings'] as num?)?.toDouble() ?? 0.0),
            Sales('Books', (decoded['booksEarnings'] as num?)?.toDouble() ?? 0.0),
            Sales('Fashion', (decoded['fashionEarnings'] as num?)?.toDouble() ?? 0.0),
          ];
          developer.log('✅ [AdminAnalytics] sales parsed: ${sales.length} categories', name: 'AdminServices');
        }
          
       );
    } catch (e, stackTrace) {
      developer.log('❌ [AdminOrders] Exception: $e', name: 'AdminServices', error: e, stackTrace: stackTrace);
      showSnackBar(context, e.toString());
    }
    return {
      'sales' : sales,
      'totalEarning' : totalEarning,
    };
  }
}
