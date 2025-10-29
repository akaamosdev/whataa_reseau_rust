import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:whataa/api/api_url.dart';
import 'package:whataa/api/helper_function.dart';
import 'package:whataa/models/api_response.dart';
import 'package:whataa/models/fournisseur.dart';

Future<ApiResponse> fournisseurInsert(model) async {
 ApiResponse api_r = ApiResponse();
  try {
    Map<String, dynamic> data = model.toMap();
    final response = await http.post(
      headers: await headerCustom(),
      Uri.parse(fournisseurURL),
      body: jsonEncode(data),
    );  
    
    if (response.statusCode == 201 || response.statusCode == 200) {
      final dataRep = utf8.decode(response.bodyBytes);
      api_r.data = jsonDecode(dataRep)['message'];
    } else {
      api_r.error = "Error serveur";
    }
  } catch (e) {
    api_r.error = e.toString();
  }
  return api_r;
}

//update
Future<ApiResponse> fournisseurUpdate(model) async {
 ApiResponse api_r = ApiResponse();
  try {
    Map<String, dynamic> data = model.toMap();
    final response = await http.put(
      headers: await headerCustom(),
      Uri.parse(fournisseurURL),
      body: jsonEncode(data),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      final dataRep = utf8.decode(response.bodyBytes);
      api_r.data = jsonDecode(dataRep)['message'];
    } else {
      api_r.error = "Error serveur";
    }
  } catch (e) {
    api_r.error = e.toString();
  }
  return api_r;
}

//get datas
Future<List<Map<String, dynamic>>> fournisseurAll() async {
  /* final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
SELECT * FROM fournisseurs
''');
  return datas; */
  return [];
}

Future<List<Map<String, dynamic>>> fournisseurPaginate(int offset, String search) async {
  List<Map<String, dynamic>> data = [];
  try {
    final resp = await http.get(
      Uri.parse("$fournisseurURL?offset=${offset.toString()}&search=$search"),
      headers: await headerCustom(),
    );
    if (resp.statusCode == 200) {
      final dataDecode = utf8.decode(resp.bodyBytes);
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

//
Future<List<Map<String, dynamic>>> fournisseurSearch(String search) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
SELECT * FROM fournisseurs WHERE code LIKE '%$search%' OR ( denomination LIKE '%$search%' OR phone_mobil LIKE '%$search%')
''');
  return datas; */
   return [];
}

//get by id
Future<Map<String, dynamic>> fournisseurBy(String id) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT four.*, 
SUM(COALESCE(t_documents.montant_net,0)) - COALESCE(ABS(SUM(t_reglements.montant)),0) AS solde
FROM fournisseurs four

LEFT JOIN (
    SELECT fournisseur_id, SUM(montant_net) AS montant_net FROM documents
    WHERE documents.type_doc = 1
    GROUP BY fournisseur_id
  ) AS t_documents ON t_documents.fournisseur_id=four.id 

  LEFT JOIN (
    SELECT fournisseur_id, SUM(montant) AS montant
    FROM reglements
    GROUP BY fournisseur_id
  ) AS t_reglements ON t_reglements.fournisseur_id=four.id 

  WHERE four.id='$id'
''');
  return datas[0]; */
   return {};
}

////client
Future<List<Map<String, dynamic>>> mvtFournisseurAll(int offset) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT reglements.*,fournisseurs.denomination AS fourni, caisses.name AS caisse, 
  mode_paiements.name AS modePay
  FROM reglements 
  INNER JOIN fournisseurs ON fournisseurs.id=reglements.fournisseur_id
  INNER JOIN caisses ON reglements.caisse_id=caisses.id
  INNER JOIN mode_paiements ON reglements.mode_paiement_id=mode_paiements.id
  WHERE reglements.fournisseur_id != '' AND reglements.document_id=''
  GROUP BY reglements.id 
  ORDER BY reglements.reglement_num DESC
  LIMIT 25 OFFSET $offset
''');
  return datas; */
   return [];
}
