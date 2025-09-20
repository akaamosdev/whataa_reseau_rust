import 'package:whataa/data_helpers/dbase_second.dart';

class TypeDepense {
  String? id;
  String? code;
  String? name; 
  String? boutique_id; 
  int? synchronise; 

  TypeDepense({
    required this.id, 
  required this.code,
   required this.name, 
  required this.boutique_id, 
  required this.synchronise});

  Map<String,dynamic> toMap(){
    return {
      "id":id,"code":code,"name":name,"boutique_id":boutique_id,"synchronise":synchronise,
    };
  }
}

//all get data
Future<List<Map<String, dynamic>>> typeAll() async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(''' 
  SELECT type_depenses.*, depenses.id AS depense FROM type_depenses 
  LEFT JOIN depenses ON depenses.type_depense_id=type_depenses.id
  GROUP BY type_depenses.id
   ''');
  return datas; */
   return [];
}