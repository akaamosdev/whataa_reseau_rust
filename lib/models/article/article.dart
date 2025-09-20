
import 'package:intl/intl.dart';

class Article {
  String? id;
  String? compagny_id;
  String? code;
  String? code_bar;
  String? name;
  String? sous_famille_id;
  String? marque_id;
  String? unite_id;
  int? is_stock;
  double? alert_stock;
  String? image;
  int? synchronise;
  //
  double? stock;

  Article({
    required this.id,
    this.compagny_id,
    this.code,
    this.code_bar,
    this.name,
    this.sous_famille_id,
    this.marque_id,
    this.unite_id,
    required this.is_stock,
    this.alert_stock,
    this.image,
    required this.synchronise,
    this.stock,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      'compagny_id': compagny_id,
      'code': code,
      'code_bar': code_bar,
      'name': name,
      "sous_famille_id": sous_famille_id,
      'marque_id': marque_id,
      'unite_id': unite_id,
      'is_stock': is_stock,
      'alert_stock': alert_stock,
      'image': image,
      "created_at": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
      'synchronise': synchronise,
    };
  }
}
