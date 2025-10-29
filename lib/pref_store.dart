import 'package:shared_preferences/shared_preferences.dart';

Future<void> storeSessionToken(Map<String, dynamic> datas) async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  
  final privileges = (datas["privileges"] as List).cast<String>();

  pref.setStringList("privileges", privileges);
  pref.setString("token", datas['token']);
  final user=datas['user'];
  pref.setStringList("user", [
    user['id'],
    user['name'],
    user['role_id'].toString(),
    user['boutique_id'],
    user['email'],
  ]);
  
}
Future<void> storeSessionAdmin(Map<String, dynamic> datas) async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  
 // final privileges = (datas["privileges"] as List).cast<String>();

//  pref.setStringList("privileges", privileges);
  pref.setString("token", datas['token']);
  pref.setStringList("user", [
    datas['userId'],
    datas['userName'],
    datas['userRoleId'].toString(),
    datas['boutiqueId'],
    datas['email'],
  ]);
  await pref.setInt("saleNegative", 0);
  await pref.setString('userId', datas['userId']);
  await pref.setString("devise", "FCFA");

  //
 await pref.setString("uniteId", datas["uniteId"]);
 await pref.setString("depotId", datas["depot_id"]);
 await pref.setString("marqueId", datas["marqueId"]);
 await pref.setString("sousFamilleId", datas["sousFamilleId"]);
 await pref.setString("caisse_id", datas["caisse_id"]);
 await pref.setString("modePaimentID", datas["modePaimentID"]);
  
}