//delete
import '../data_helpers/dbase_second.dart';

Future<bool> deleteReglement(String id) async {
  /* final db = await DatabaseHelper.instance.database;
  final regle = await db
      .query("reglement_documents", where: 'reglement_id=?', whereArgs: [id]);
  if (regle.isEmpty) {
    db.delete('reglements', where: 'id=?', whereArgs: [id]);
    return true;
  } */
  return false;
}
