import 'package:intl/intl.dart';

class Boutique {
  String? id;
  String? compagny_id;
  String? code;
  String? name;
  int? synchronise;

  Boutique(
      {required this.id,
      required this.compagny_id,
      required this.code,
      required this.name,
      required this.synchronise});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'compagny_id': compagny_id,
      'code': code,
      'name': name,
      'created_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
      'synchronise': synchronise
    };
  }
}
