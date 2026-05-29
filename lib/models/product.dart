import 'dart:convert';

import 'package:flutter_application/models/rating.dart';

class Product {
  final String name;
  final String description;
  final double quantity;
  final List<String> images;
  final String category;
  final double price;
  final String? id;
  final List<Rating>? rating; 

  Product({
    required this.name,
    required this.description,
    required this.quantity,
    required this.images,
    required this.category,
    required this.price,
    this.id,
    this.rating,
  });

  // Convert Product to JSON
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'quantity': quantity,
      'images': images,
      'category': category,
      'price': price,
      'id': id, 
      'rating': rating, 
    };
  }

  // Create Product from JSON
  factory Product.fromMap(Map<String, dynamic> json) {
    return Product(
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      quantity: (json['quantity'] ?? 0).toDouble(),
      images: List<String>.from(json['images'] ?? []),
      category: json['category'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      id: json['_id'] ?? json['id'] ?? '',
      rating: json['ratings'] != null ? List<Rating>.from(json['ratings']?.map((x) => Rating.fromMap(x))) : null);
    
  }

  String toJson() => jsonEncode(toMap());
  factory Product.fromJson(String source) =>
      Product.fromMap(jsonDecode(source));
}
