import 'dart:convert';

import 'package:flutter_application/models/product.dart';

class Order {
  final String id;
  final List<Product> products;
  final List<int> quantity;
  final String address;
  final String userId;
  final int orderedAt;
  int status;
  final double totalPrice;
  Order({
    required this.id,
    required this.products,
    required this.quantity,
    required this.address,
    required this.userId,
    required this.orderedAt,
    required this.status,
    required this.totalPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'products': products.map((x) => x.toMap()).toList(),
      'quantity': quantity,
      'address': address,
      'userId': userId,
      'orderedAt': orderedAt,
      'status': status,
      'totalPrice': totalPrice,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    final rawProducts = (map['products'] as List?) ?? [];
    return Order(
      id: map['_id'] ?? '',
      products: List<Product>.from(
        rawProducts
            .where((x) => x['product'] != null)
            .map((x) => Product.fromMap(x['product'] as Map<String, dynamic>)),
      ),
      quantity: List<int>.from(
        rawProducts.map((x) => (x['quantity'] as num?)?.toInt() ?? 0),
      ),
      address: map['address'] ?? '',
      userId: map['userId'] ?? '',
      orderedAt: (map['orderedAt'] as num?)?.toInt() ?? 0,
      status: (map['status'] as num?)?.toInt() ?? 0,
      totalPrice: (map['totalPrice'] as num?)?.toDouble() ?? 0.0,
    );
  }

  String toJson() => json.encode(toMap());

  factory Order.fromJson(String source) => Order.fromMap(json.decode(source));
}