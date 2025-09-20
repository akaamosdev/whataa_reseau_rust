import 'package:whataa/data_helpers/dbase_second.dart';

Future<List<Map<String, dynamic>>> sousFamilleAll(String table) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(''' 
  SELECT sous_familles.*, familles.name AS famille FROM $table
  INNER JOIN familles ON familles.id=sous_familles.famille_id
   ''');
  return datas; */
   return [];
}
//
Future<List<Map<String, dynamic>>> sousFamilleAByFamille(String id) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(''' 
  SELECT sous_familles.*, familles.name AS famille FROM sous_familles 
  INNER JOIN familles ON familles.id=sous_familles.famille_id
  WHERE famille_id='$id'
   ''');
  return datas; */
   return [];
}