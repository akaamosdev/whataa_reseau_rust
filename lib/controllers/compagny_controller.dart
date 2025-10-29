import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:whataa/api/api_url.dart';
import 'package:whataa/api/helper_function.dart';
import 'package:whataa/models/api_response.dart';
import 'package:whataa/pref_store.dart';

Future<ApiResponse> createCompagny(Map<String, dynamic> datas) async {
  ApiResponse api_r = ApiResponse();
  try {
    final response = await http.post(
      headers: await headerCustom(),
      Uri.parse(createCompagnyURL),
      body: jsonEncode(datas),
    );
  //  print(response.body);
    if (response.statusCode == 201 || response.statusCode == 200) {
      final dataRep = utf8.decode(response.bodyBytes);
      var data = jsonDecode(dataRep);
      api_r.data = data['message'];
      await uploadImageSend(
        File(datas['imageProd']),
        data['compagny_id'],
        "compagnies",
      );
      await storeSessionAdmin(data);
    } else {
      api_r.error = "Error serveur";
    }
  } catch (e) {
    api_r.error = e.toString();
  }
  return api_r;
}
