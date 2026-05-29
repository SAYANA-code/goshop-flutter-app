import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application/common/widgets/bottom_bar.dart';
import 'package:flutter_application/constants/error_handling.dart';
import 'package:flutter_application/constants/global_variable.dart';
import 'package:flutter_application/constants/utils.dart';
import 'package:flutter_application/models/user.dart';
import 'package:flutter_application/provider/user_provider.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  Future<void> signUpUser({
    required BuildContext context,
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      User user = User(
        id: '',
        name: name,
        email: email,
        address: '',
        password: password,
        type: '',
        token: '',
        cart: [],
      );

      http.Response res = await http.post(
        Uri.parse('$uri/api/signup'),
        body: user.toJson(),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          showSnackBar(
            context,
            "Account created! Login with the same credentials",
          );
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

  Future<void> signInUser({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    print('[AUTH] signInUser called');
    print('[AUTH] URI: $uri/api/signin');
    print('[AUTH] Email: $email');
    try {
      print('[AUTH] Sending POST request...');
      http.Response res = await http.post(
        Uri.parse('$uri/api/signin'),
        body: jsonEncode({'email': email, 'password': password}),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print('[AUTH] ❌ Request TIMED OUT after 10 seconds!');
          throw Exception('Connection timed out. Is your phone on the same WiFi as your Mac?');
        },
      );

      print('[AUTH] Response received! Status: ${res.statusCode}');
      print('[AUTH] Response body: ${res.body}');

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () async {
          print('[AUTH] ✅ Sign in successful!');
          SharedPreferences prefs = await SharedPreferences.getInstance();
          Provider.of<UserProvider>(context, listen: false).setUser(res.body);
          await prefs.setString('x-auth-token', jsonDecode(res.body)['token']);
          Navigator.pushNamedAndRemoveUntil(
            context,
            BottomBar.routeName,
            (route) => false,
          );
        },
      );
    } catch (e) {
      print('[AUTH] ❌ Exception: $e');
      showSnackBar(context, e.toString());
    }
  }

  Future<void> getUserData({required BuildContext context}) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('x-auth-token') ?? '';

      // Skip network call entirely if no token saved — shows login screen instantly
      if (token.isEmpty) return;

      var tokenRes = await http.post(
        Uri.parse('$uri/api/tokenIsValid'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token,
        },
      );

      var response = jsonDecode(tokenRes.body);

      if (response == true) {
        //get user data
        http.Response userRes = await http.get(
          Uri.parse('$uri/api/'),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'x-auth-token': token,
          },
        );

        if (userRes.statusCode == 200) {
          var userProvider = Provider.of<UserProvider>(context, listen: false);
          userProvider.setUser(userRes.body);
        }
      }
    } catch (e) {
      print('Error fetching user data: $e');
    }
  }
}
