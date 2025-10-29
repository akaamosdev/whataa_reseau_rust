
import 'package:intl/intl.dart';

class Article {
  String? id;
  String? boutique_id;
  String? code;
  String? code_bar;
  String? name;
  String? sous_famille_id;
  String? marque_id;
  String? unite_id;
  int? is_stock;
  double? alert_stock;
  double?price_buy;
  double?price_seller;
  double?stock;
  String? image;
  int? synchronise;

  Article({
    required this.id,
    this.boutique_id,
    this.code,
    this.code_bar,
    this.name,
    this.sous_famille_id,
    this.marque_id,
    this.unite_id,
    this.alert_stock,
    required this.is_stock,
    required this.price_buy,
    required this.price_seller,
    required this.stock,
    this.image,
    required this.synchronise,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      'boutique_id': boutique_id,
      'code': code,
      'code_bar': code_bar,
      'name': name,
      "sous_famille_id": sous_famille_id,
      'marque_id': marque_id,
      'unite_id': unite_id,
      'is_stock': is_stock,
      'alert_stock': alert_stock,
      'price_buy': price_buy,
      'price_seller': price_seller,
      'stock': stock,
      'image': image,
      "created_at": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
      'synchronise': synchronise,
    };
  }
}
