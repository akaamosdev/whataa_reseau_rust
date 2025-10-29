import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:whataa/api/helper_function.dart';

Future<List<Map<String, dynamic>>> getDataGet(String url) async {
 List<Map<String, dynamic>> data = [];
  try {
    final resp = await http.get(
      Uri.parse(url),
      headers: await headerCustom(),
    );
    if (resp.statusCode == 200) {
      final dataDecode= utf8.decode(resp.bodyBytes);
      data =
          (jsonDecode(dataDecode) as List)
              .map((e) => e as Map<String, dynamic>)
              .toList();
    }
   // print(resp.body);
  } catch (e) {
    print(e.toString());
  }
  return data;
}