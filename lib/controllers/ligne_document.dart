import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:whataa/api/api_url.dart';
import 'package:whataa/models/api_response.dart';
import 'package:whataa/models/document.dart';
import 'package:whataa/models/ligne_documents.dart';
import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<int> ligneDocumentInsert(LigneDocument ligneDocument) async {
 /*  final db = await DatabaseHelper.instance.database;
  return db.insert(
    "ligne_documents",
    ligneDocument.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

//
Future<List<Map<String, dynamic>>> ligneByDocumentId(
    {required String documentId}) async {
  /* final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT ligne.qte,ligne.article_id AS artId
  FROM ligne_documents ligne
  WHERE ligne.document_id='$documentId'
''');
  return datas; */
   return [];
}

Future<ApiResponse> saveDocumentWithLignes(Document doc, List<LigneDocument> ligs, dynamic reglement) async {

ApiResponse rp=ApiResponse();
// on part de doc.toMap()
  try {
    final payload = doc.toMap();

  // et on ajoute les lignes
  payload["ligs"] = ligs.map((l) => l.toMap()).toList();
  payload['reglement']=reglement?.toMap();

  final resp = await http.post(
    Uri.parse(venteURL),
    headers: {
      "Content-Type": "application/json",
      "Accept": "application/json",
    },
    body: jsonEncode(payload),
  );
  print(resp.body);
  if (resp.statusCode == 201) {
    rp.data="Document enregistré avec succès";
  } else {
    rp.error=resp.body;
  }
  } catch (e) {
    rp.error=e.toString();
  }
  return rp;
}
