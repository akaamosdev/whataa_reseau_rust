import 'dart:convert';

import 'package:whataa/api/api_url.dart';
import 'package:http/http.dart' as http;
import 'package:whataa/api/helper_function.dart';
import 'package:whataa/models/api_response.dart';

Future<ApiResponse> insertDataParam(dynamic model, String table) async {
  ApiResponse api_r = ApiResponse();
  try {
    Map<String, dynamic> data = model.toMap();
    data['table'] = table;
    final response = await http.post(
      headers: await headerCustom(),
      Uri.parse(familleURL),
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
Future<ApiResponse> updateDataParam(dynamic model, String table) async {
  ApiResponse api_r = ApiResponse();
  try {
    Map<String, dynamic> data = model.toMap();
    data['table'] = table;
    final response = await http.put(
      headers: await headerCustom(),
      Uri.parse(familleURL),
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

Future<int> updateColumnn(
  Map<String, dynamic> columns,
  String table,
  String id,
) async {
  /*   final db = await DatabaseHelper.instance.database;
  return db.update(
    table,
    columns,
    where: 'id=?',
    whereArgs: [id],
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

Future<int> chooseDefaut(
  Map<String, dynamic> columns,
  String table,
  String id,
) async {
  /*   final db = await DatabaseHelper.instance.database;
  db.update(table, {'defaut': 0}, conflictAlgorithm: ConflictAlgorithm.replace);
  return db.update(
    table,
    columns,
    where: 'id=?',
    whereArgs: [id],
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

//delete
Future<int> tableDelete(String table, String id) async {
  /*   final db = await DatabaseHelper.instance.database;
  return db.delete(table, where: 'id=?', whereArgs: [id]); */
  return 0;
}

Future<int> deleteArticle(String table, String id) async {
  /*   final db = await DatabaseHelper.instance.database;
  db.delete('article_boutiques', where: 'article_id=?', whereArgs: [id]);
  db.delete('ligne_documents', where: 'article_id=?', whereArgs: [id]);
  return db.delete('articles', where: 'id=?', whereArgs: [id]); */
  return 0;
}

//all get data
Future<List<Map<String, dynamic>>> familleAll(String table) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(''' SELECT * FROM $table ''');
  return datas; */
  return [];
}


Future<List<Map<String, dynamic>>> depotAllByDefaut() async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas =
      await db.rawQuery(''' SELECT * FROM depots ORDER BY defaut DESC ''');
  return datas; */
  return [];
}

Future<List<Map<String, dynamic>>> caisseAll() async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT caisses.*,
  COALESCE(regle_clients.mont_client,0)-COALESCE(regle_fourns.mont_fourn,0)-
  COALESCE(deps.mont_deps,0) + COALESCE(regle_mvts.mont_mvt,0) AS solde 
  FROM caisses 
  LEFT JOIN(
    SELECT caisse_id, SUM(montant) AS mont_client FROM reglements
    WHERE client_id !='' GROUP BY caisse_id
  ) AS regle_clients ON regle_clients.caisse_id=caisses.id
  LEFT JOIN(
    SELECT caisse_id, SUM(montant) AS mont_fourn FROM reglements
    WHERE fournisseur_id !='' GROUP BY caisse_id
  ) AS regle_fourns ON regle_clients.caisse_id=caisses.id
   LEFT JOIN(
    SELECT caisse_id, SUM(montant) AS mont_deps FROM depenses GROUP BY caisse_id
  ) AS deps ON deps.caisse_id=caisses.id

  LEFT JOIN(
    SELECT caisse_id, SUM(montant) AS mont_mvt FROM reglements
    WHERE fournisseur_id IS NULL AND client_id IS NULL GROUP BY caisse_id
  ) AS regle_mvts ON regle_mvts.caisse_id=caisses.id
  ''');
  return datas; */
  return [];
}

//all get data
Future<List<Map<String, dynamic>>> getParams(String table) async {
  List<Map<String, dynamic>> data = [];
  try {
    final resp = await http.get(
      Uri.parse(paramGetURL+table),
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

//get last
Future<int> lastId(String table,{int type_doc=0}) async {
  try {
    final resp= await http.post(Uri.parse(lastCountURL),
    headers: await headerCustom() ,
    body: jsonEncode({
      "table":table,
      "type_doc":type_doc.toString()
    }));
    if (resp.statusCode==200) {
      return int.parse(jsonDecode(resp.body)['count'].toString())+1;
    } 
  } catch (e) {
    print(e.toString());
  }
return 0;
}
