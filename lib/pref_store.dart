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
