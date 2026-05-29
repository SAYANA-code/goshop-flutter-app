import 'package:flutter/material.dart';
import 'package:flutter_application/models/user.dart';

class UserProvider extends ChangeNotifier {
  User _user = User(
    id: '',
    name: '',
    email: '',
    address: '',
    password: '',
    type: '',
    token: '',
    cart: [],
  );

  User get user => _user;

  void setUser(String user) {
    _user = User.fromJson(user);
    notifyListeners();
  }

  void setUserFromModel(User user) {
    _user = user;
    notifyListeners();
  }

  /// ✅ Use this for logout — avoids calling jsonDecode('') which throws FormatException
  void clearUser() {
    _user = User(
      id: '',
      name: '',
      email: '',
      address: '',
      password: '',
      type: '',
      token: '',
      cart: [],
    );
    notifyListeners();
  }
}