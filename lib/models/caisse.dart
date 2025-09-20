import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:intl/intl.dart';

class Caisse {
  String? id;
  String? code;
  String? name;
  String? boutique_id;
  int? statut;
  int? synchronise;

  Caisse(
      {required this.id,
      required this.code,
      required this.name,
      this.boutique_id,
      this.statut,
      required this.synchronise});
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      "code": code,
      "name": name,
      'boutique_id': boutique_id,
      "statut": statut,
      'created_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
      "synchronise": synchronise
    };
  }
}

Future<bool> caisseDelete(String id) async {
  /* final db = await DatabaseHelper.instance.database;
  var regle =
      await db.query('reglements', where: 'caisse_id=?', whereArgs: [id]);
  var depense =
      await db.query('depenses', where: 'caisse_id=?', whereArgs: [id]);
  if (regle.isNotEmpty || depense.isNotEmpty) {
    return false;
  } else {
    db.delete('caisses', where: 'id=?', whereArgs: [id]);
    return true;
  } */
 return false;
}
