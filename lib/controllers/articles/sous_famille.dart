import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:whataa/api/api_url.dart';
import 'package:whataa/api/helper_function.dart';

import 'package:whataa/models/api_response.dart';

Future<List<Map<String, dynamic>>> sousFamilleAll() async {
  List<Map<String, dynamic>> data = [];
  try {
    final resp = await http.get(
      Uri.parse(sousfamilleURL),
      headers: await headerCustom(),
    );
    if (resp.statusCode == 200) {
      final dataDecode= utf8.decode(resp.bodyBytes);
      data =
          (jsonDecode(dataDecode) as List)
              .map((e) => e as Map<String, dynamic>)
              .toList();
    }
  } catch (e) {
    print(e.toString());
  }
  return data;
}
Future<ApiResponse> sousFamilleInsert(dynamic model) async {
  ApiResponse api_r = ApiResponse();
  try {
    Map<String, dynamic> data = model.toMap();
    final response = await http.post(
      headers: await headerCustom(),
      Uri.parse(sousfamilleURL),
      body: jsonEncode(data),
    );
    if (response.statusCode == 201 || response.statusCode==200) {
      final dataRep=utf8.decode(response.bodyBytes);
      api_r.data = jsonDecode(dataRep)['message'];
    }else{
      api_r.error="Error serveur";
    }
    
  } catch (e) {
    api_r.error = e.toString();
  }
  return api_r;
}
Future<ApiResponse> sousFamilleUpdate(dynamic model) async {
  ApiResponse api_r = ApiResponse();
  try {
    Map<String, dynamic> data = model.toMap();
    final response = await http.put(
      headers: await headerCustom(),
      Uri.parse(sousfamilleURL),
      body: jsonEncode(data),
    );
    if (response.statusCode == 201 || response.statusCode==200) {
      final dataRep=utf8.decode(response.bodyBytes);
      api_r.data = jsonDecode(dataRep)['message'];
    }else{
      api_r.error="Error serveur";
    }
    
  } catch (e) {
    api_r.error = e.toString();
  }
  return api_r;
}
//
Future<List<Map<String, dynamic>>> sousFamilleAByFamille(String familleId) async {
List<Map<String, dynamic>> data = [];
  try {
    final resp = await http.get(
      Uri.parse(sousFamilleByFamille+familleId),
      headers: await headerCustom(),
    );
    if (resp.statusCode == 200) {
      final dataDecode= utf8.decode(resp.bodyBytes);
      data =
          (jsonDecode(dataDecode) as List)
              .map((e) => e as Map<String, dynamic>)
              .toList();
    }
  } catch (e) {
    print(e.toString());
  }
  return data;
}