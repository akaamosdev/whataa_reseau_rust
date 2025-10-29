import 'package:whataa/data_helpers/dbase_second.dart';

class SousFamille {
   String? id;
   String? code;
   String? name;
   String? famille_id;
   int? synchronise;

   SousFamille({required this.id, required this.code, required this.name,required this.famille_id, required this.synchronise});

   Map<String,dynamic> toMap(){
    return {
      'id':id,'code':code,'name':name,'famille_id':famille_id,'synchronise':synchronise
    };
   }
  
}
Future<Map<String, dynamic>> sousFamilleByFamille(String table, String familleId) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
    SELECT * FROM $table WHERE famille_id='$familleId'
''');
  return datas.isNotEmpty? datas[0]:{}; */
  return {};
}