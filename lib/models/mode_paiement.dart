import 'package:whataa/data_helpers/dbase_second.dart';

class ModePaiement {
   String? id;
   String? name;
   String? compagny_id;
   int? synchronise;

   ModePaiement({required this.id, required this.name,required this.compagny_id,  this.synchronise });

   Map<String,dynamic> toMap(){
    return {
      'id':id,'name':name,"compagny_id":compagny_id,"synchronise":synchronise
    };
   }

}
Future<Map<String, dynamic>> modePaiementDefault() async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(''' 
  SELECT mode_paiements.id AS mode  FROM mode_paiements 
  ''');
  return datas[0]; */
  return {};
}
