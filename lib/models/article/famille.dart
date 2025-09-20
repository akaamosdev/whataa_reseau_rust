import 'package:whataa/data_helpers/dbase_second.dart';

class Famille {
   String? id;
   String? compagny_id;
   String? code;
   String? name;
   int? synchronise;

   Famille({required this.id,required this.compagny_id, required this.code, required this.name, required this.synchronise});

   Map<String,dynamic> toMap(){
    return {
      'id':id,'compagny_id':compagny_id,'code':code,'name':name,'synchronise':synchronise
    };
   }
  
}

//
Future<Map<String, dynamic>> familleByName(String table, String name) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
    SELECT * FROM $table WHERE name='$name'
''');
  return datas.isNotEmpty?datas[0]:{}; */
  return {};
}