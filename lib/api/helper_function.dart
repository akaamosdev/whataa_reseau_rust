
import 'package:whataa/controllers/user_controller.dart';

Future<Map<String,String>>headerCustom()async{
  var headerCustom={
      'Accept': 'application/json',
      'Content-type': 'application/json',
      'Authorization': 'Bearer ${ await getToken()}',
    };
    return headerCustom;
}