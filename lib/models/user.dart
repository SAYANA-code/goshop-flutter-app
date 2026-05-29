import 'dart:convert';

class User {
  final String id;
  final String name;
  final String email;
  final String address;
  final String password;
  final String type;
  final String token;
  final List<dynamic> cart;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.address,
    required this.password,
    required this.type,
    required this.token,
    required this.cart,
  });

  // Convert User to JSON
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'address': address,
      'password': password,
      'type': type,
      'token': token,
      'cart': cart
    };
  }

  // Create User from JSON
  factory User.fromMap(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? '',
      password: json['password'] ?? '',
      type: json['type'] ?? '',
      token: json['token'] ?? '',
      cart: List<Map<String, dynamic>>.from(json['cart']?.map((x)=>  Map<String, dynamic>.from(x)))
    );
  }

  String toJson() => jsonEncode(toMap());
  factory User.fromJson(String source) => User.fromMap(jsonDecode(source));

  // copyWith method for creating a copy with optional field updates
  User copyWith({
    String? id,
    String? name,
    String? email,
    String? address,
    String? password,
    String? type,
    String? token,
    List<dynamic>? cart,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      address: address ?? this.address,
      password: password ?? this.password,
      type: type ?? this.type,
      token: token ?? this.token,
      cart: cart ?? this.cart,
    );
  }
}
