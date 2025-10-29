import 'package:whataa/api/api_url.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:http/http.dart' as http;
import 'dart:io';

import 'package:whataa/models/api_response.dart';


Future<Map<String,String>>headerCustom()async{
  var headerCustom={
      'Accept': 'application/json',
      'Content-type': 'application/json',
      'Authorization': 'Bearer ${ await getToken()}',
    };
    return headerCustom;
}
//

Future<void> uploadImageSend(File imageFile, String id, String table) async {
  var request = http.MultipartRequest(
    'POST',
    Uri.parse(uploadURL),
  );
  request.headers.addAll(await headerCustom());
  // Champs texte
  request.fields['id'] = id;
  request.fields['table'] = table;
  // ajoute l'image au champ "image"
  request.files.add(
    await http.MultipartFile.fromPath(
      'upload_image', // <-- le nom du champ doit correspondre
      imageFile.path,
    ),
  );
  
  var response = await request.send();
  if (response.statusCode == 200) {
  } else {
    print("Erreur: ${await response.stream.bytesToString()}");
  }
}
//

Future<ApiResponse> uploadExcel(File excelFile) async {
  ApiResponse _aipR=ApiResponse();
  try {
    var request = http.MultipartRequest(
    'POST',
    Uri.parse(importArticleURL),
  );

  request.headers.addAll(await headerCustom());
  request.fields['boutique_id']= await getBoutiqueId();
  request.fields['depot_id']= await getdepotDefautId();
  request.files.add(await http.MultipartFile.fromPath('file', excelFile.path));

  var response = await request.send();
  var body = await response.stream.bytesToString();
  if (response.statusCode==200) {
    _aipR.data="Article importer avec succès";
  }else{
    _aipR.error=body;
  }
  } catch (e) {
    print(e.toString());
  }
return _aipR;
}
