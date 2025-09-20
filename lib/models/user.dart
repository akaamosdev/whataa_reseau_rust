import 'package:flutter/foundation.dart' show immutable;
import 'package:intl/intl.dart';

@immutable
class User {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String password;
  final String boutique_id;
  final String depot_id;
  final int role_id;
  final int statut;
  final int synchronise;

  const User({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.password,
    required this.boutique_id,
    required this.depot_id,
    required this.role_id,
    required this.statut,
    required this.synchronise,
  });
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "phone": phone,
      "email": email,
      "password": password,
      "boutique_id": boutique_id,
      "depot_id": depot_id,
      "role_id": role_id,
      "statut": statut,
      "synchronise": synchronise,
      "created_at": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
    };
  }

  // function to convert json data to user model
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['user']['id'],
      name: json['user']['name'],
      phone: json['user']['phone'],
      email: json['user']['email'],
      password: json['user']['password'],
      boutique_id: json['user']['boutique_id'],
      depot_id: json['user']['depot_id'],
      role_id: json['user']['role_id'],
      statut: json['user']['statut'],
      synchronise: json['user']['synchronise'],
    );
  }
}
