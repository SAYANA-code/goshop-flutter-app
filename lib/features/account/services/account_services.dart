import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_application/constants/error_handling.dart';
import 'package:flutter_application/constants/global_variable.dart';
import 'package:flutter_application/constants/utils.dart';
import 'package:flutter_application/features/auth/screens/auth_screen.dart';
import 'package:flutter_application/models/order.dart';
import 'package:flutter_application/provider/user_provider.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountServices {
  Future<List<Order>> fetchMyOrders({
    required BuildContext context,
  }) async {
    final userProvider = Provider.of<UserProvider>(
      context,
      listen: false,
    );

    List<Order> orderList = [];

    try {
      final token = userProvider.user.token;
      final url = '$uri/api/orders/me';

      developer.log('📦 [Orders] Fetching orders from: $url', name: 'AccountServices');
      developer.log(
        '🔑 [Orders] Token: ${token.isEmpty ? "EMPTY (not logged in!)" : "${token.substring(0, token.length.clamp(0, 20))}..."}',
        name: 'AccountServices',
      );

      if (token.isEmpty) {
        developer.log('❌ [Orders] Aborting — token is empty, user not authenticated.', name: 'AccountServices');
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

      developer.log('📡 [Orders] Response status: ${res.statusCode}', name: 'AccountServices');
      developer.log('📄 [Orders] Response body: ${res.body}', name: 'AccountServices');

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          final decoded = jsonDecode(res.body);
          developer.log('✅ [Orders] API returned ${decoded.length} order(s)', name: 'AccountServices');

          for (int i = 0; i < decoded.length; i++) {
            try {
              final order = Order.fromMap(decoded[i]);
              orderList.add(order);
              developer.log('✅ [Orders] Parsed order ${i + 1}/${decoded.length}: id=${order.id}', name: 'AccountServices');
            } catch (parseErr) {
              developer.log('❌ [Orders] Failed to parse order at index $i: $parseErr', name: 'AccountServices');
              developer.log('❌ [Orders] Raw order data: ${decoded[i]}', name: 'AccountServices');
            }
          }

          developer.log('🎉 [Orders] Successfully loaded ${orderList.length} order(s)', name: 'AccountServices');
        },
      );
    } catch (e, stackTrace) {
      developer.log('❌ [Orders] Exception: $e', name: 'AccountServices', error: e, stackTrace: stackTrace);
      showSnackBar(context, e.toString());
    }

    return orderList;
  }

  void logOut(BuildContext context, UserProvider userProvider) async {
    try {
      debugPrint('[Logout] Starting logout...');

      // 1. Clear the stored token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('x-auth-token', '');
      debugPrint('[Logout] Token cleared from SharedPreferences.');

      // 2. ✅ FIX: Use clearUser() — NOT setUser('').
      //    setUser('') calls User.fromJson('') → jsonDecode('') → FormatException crash.
      userProvider.clearUser();
      debugPrint('[Logout] UserProvider cleared.');

      // 3. Guard: widget may have unmounted during the awaits above
      if (!context.mounted) {
        debugPrint('[Logout] Context unmounted — skipping navigation.');
        return;
      }

      // 4. Navigate to auth screen, removing all previous routes
      debugPrint('[Logout] Navigating to AuthScreen...');
      Navigator.pushNamedAndRemoveUntil(
        context,
        AuthScreen.routeName,
        (route) => false,
      );
      debugPrint('[Logout] ✅ Logout complete.');
    } catch (e, stack) {
      debugPrint('[Logout] ❌ Error: $e\n$stack');
      if (context.mounted) showSnackBar(context, e.toString());
    }
  }
}
