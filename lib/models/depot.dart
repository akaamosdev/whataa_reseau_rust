import 'package:intl/intl.dart';

import '../data_helpers/dbase_second.dart';

class Depot {
  final String id;
  final String boutique_id;
  final String code;
  final String name;
  final int defaut;
  final int synchronise;

  const Depot({
    required this.id,
    required this.boutique_id,
    required this.code,
    required this.name,
    required this.defaut,
    required this.synchronise,
  });
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "boutique_id": boutique_id,
      "code": code,
      "name": name,
      "defaut": defaut,
      "synchronise": synchronise,
      "created_at": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
    };
  }
}

///function
Future<List<Map<String, dynamic>>> depotAll() async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
    SELECT * FROM depots ''');
  return datas; */
    return [];
}
