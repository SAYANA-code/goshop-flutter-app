import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application/constants/error_handling.dart';
import 'package:flutter_application/constants/global_variable.dart';
import 'package:flutter_application/constants/utils.dart';
import 'package:flutter_application/models/product.dart';
import 'package:flutter_application/models/user.dart';
import 'package:flutter_application/provider/user_provider.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

class AddressServices {
  void saveUserAddress({
    required BuildContext context,
    required String address, 
  }) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    try {

        http.Response resp = await http.post(
          Uri.parse('$uri/api/save-user-address'),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'x-auth-token': userProvider.user.token,
          },
          body: jsonEncode({'address': address}),
        );

        httpErrorHandle(
          response: resp, 
          context: context,
          onSuccess: () {
            User user = userProvider.user.copyWith(address: jsonDecode(resp.body)['address']);
            userProvider.setUserFromModel(user);
            showSnackBar(context, 'address added successfully');
            // Navigator.pop(context);
            // onSuccess();
          },
        );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  //get all the products
  void placeOrder({required BuildContext context, required String address, required double  totalSum}) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    try {
      http.Response res = await http.post(
        Uri.parse("$uri/api/order"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': userProvider.user.token,
        },
        body: jsonEncode({
          'cart' : userProvider.user.cart,
          'totalPrice' : totalSum,
          'address' : address,
        })
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          User user = userProvider.user.copyWith(cart: []);
          userProvider.setUserFromModel(user);
          showSnackBar(context, 'order placed successfully');
          Navigator.pop(context);
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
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
}
