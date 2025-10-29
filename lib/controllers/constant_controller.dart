import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:whataa/api/api_url.dart';
import 'package:whataa/api/helper_function.dart';
import 'package:whataa/components/constant_function.dart';
import 'package:whataa/controllers/articles/famille.dart';
import 'package:whataa/controllers/ligne_document.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:whataa/models/api_response.dart';
import 'package:whataa/models/article/famille.dart';
import 'package:whataa/models/article/marque.dart';
import 'package:whataa/models/article/sous_famille.dart';
import 'package:whataa/models/article/unite.dart';
import 'package:whataa/models/boutique.dart';
import 'package:whataa/models/caisse.dart';
import 'package:whataa/models/client.dart';
import 'package:whataa/models/compagny.dart';
import 'package:whataa/models/depot.dart';
import 'package:whataa/models/document.dart';
import 'package:whataa/models/ligne_documents.dart';
import 'package:whataa/models/mode_paiement.dart';
import 'package:whataa/models/reglement.dart';
import 'package:whataa/models/type_charge.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'article_controller.dart';

Future<ApiResponse> insertDataApi(model,String url) async {
 ApiResponse api_r = ApiResponse();
  try {
    Map<String, dynamic> data = model.toMap();
    final response = await http.post(
      headers: await headerCustom(),
      Uri.parse(url),
      body: jsonEncode(data),
    );  
   // print(response.body);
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
Future<ApiResponse> updateDataApi(model,String url) async {
 ApiResponse api_r = ApiResponse();
  try {
    Map<String, dynamic> data = model.toMap();
    final response = await http.put(
      headers: await headerCustom(),
      Uri.parse(url),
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
Future<ApiResponse> soldeInitial(model) async {
 ApiResponse api_r = ApiResponse();
  try {
    Map<String, dynamic> data = model.toMap();
    final response = await http.post(
      headers: await headerCustom(),
      Uri.parse(soldeInitialURL),
      body: jsonEncode(data),
    );  
    print(response.statusCode);
    print(response.body);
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

//insert datas web
Future<int> insertDataWeb(var model, String table) async {
  /* final db = await DatabaseHelper.instance.database;
  return db.insert(table, model, conflictAlgorithm: ConflictAlgorithm.replace); */
  return 0;
}

Future<bool> verifyExists(String table, String column, String data) async {
  /* final db = await DatabaseHelper.instance.database;
  var resp = await db.query(table, where: '$column=?', whereArgs: [data]);
  if (resp.isNotEmpty) {
    return true;
  } */
  return false;
}
Future<String> articleExists(String codeBar) async {
  /* final db = await DatabaseHelper.instance.database;
  var resp = await db.rawQuery(
    "SELECT id FROM articles WHERE code_bar = ?",
    [codeBar],
  );

  if (resp.isNotEmpty) {
    return resp.first['id'].toString(); // retourne l'id trouvé
  } else {
    return ""; // aucun article trouvé
  } */
 return "";
}



Future<int> constantInsert(var model, String table) async {
 /*  final db = await DatabaseHelper.instance.database;
  return db.insert(
    table,
    model.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

//update
Future<int> constantUpdate(var model, String table) async {
 /*  final db = await DatabaseHelper.instance.database;
  return db.update(
    table,
    model.toMap(),
    where: 'id=?',
    whereArgs: [model.id],
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

//delete
Future<int> constantDelete(String table, String Id) async {
  /* final db = await DatabaseHelper.instance.database;
  return db.delete(table, where: 'id=?', whereArgs: [Id]); */
  return 0;
}

//get datas
Future<List<Map<String, dynamic>>> constantAll({required String table}) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
SELECT * FROM $table 
''');
  return datas; */
   return [];
}

//update logo
Future<int> updateLogo(String logo, String id) async {
/*   final db = await DatabaseHelper.instance.database;
  return await db.update(
    "compagnies",
    {'logo': logo},
    where: 'id = ?',
    whereArgs: [id],
  ); */
   return 0;
}

Future<int> updateColumn(String table, String id) async {
/*   final db = await DatabaseHelper.instance.database;
  return await db.update(
    table,
    {'synchronise': 1},
    where: 'id = ?',
    whereArgs: [id],
  ); */
   return 0;
}

Future<void> updateRows(String table, List<String> ids) async {
  /* final db = await DatabaseHelper.instance.database;
  Batch batch = db.batch();

  for (String id in ids) {
    batch.update(table, {'synchronise': 1}, where: 'id = ?', whereArgs: [id]);
  }

  await batch.commit(noResult: true); */ // Commit all updates in one go
}

/* Future<void> updateColumns(
    String table, List<Map<String, dynamic>> datas) async {
  final db = await DatabaseHelper.instance.database;

  Batch batch = db.batch(); // Create a batch
  for (var dataUpdate in datas) {
    batch.update(
      table,
      {'synchronise': 1},
      where: 'id = ?',
      whereArgs: [dataUpdate['id']],
    );
  }

  /* await batch.commit(noResult: true); // Execute batch
  await db.close(); */
} */

Future<List<Map<String, dynamic>>> tableSynchronise(String table) async {
 /*  final db = await DatabaseHelper.instance.database;
  return await db.query(table, where: "synchronise!=?", whereArgs: [1]); */
   return [];
}

Future<List<Map<String, dynamic>>> sendLogoApi() async {
/*   final db = await DatabaseHelper.instance.database;
  return await db.query('compagnies', where: "logo!=?", whereArgs: ['']); */
   return [];
}

Future<List<Map<String, dynamic>>> sendImageArticleApi() async {
/*   final db = await DatabaseHelper.instance.database;
  return await db.query(
    'articles',
    where: "image!=? AND synchronise!=?",
    whereArgs: ['', 1],
  ); */
   return [];
}

//get datas
Future<String> caisseDefault() async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT id FROM caisses 
''');
  return datas.first['id'].toString(); */
   return "";
}

Future<String> modePaimentDefault() async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT id FROM mode_paiements 
''');
  return datas.first['id'].toString(); */
  return "";
}

Future<Map<String, dynamic>> detailReglementFournisseur(
  String reglementId,
) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT regles.*,fournis.denomination,fournis.phone_mobil,fournis.address_mail,
  COALESCE(docs.mont_achat,0)-COALESCE(t_regles.all_regle,0)+COALESCE(retours.mont_retour,0) 
  AS solde FROM reglements AS regles

  INNER JOIN fournisseurs AS fournis ON fournis.id=regles.fournisseur_id
  LEFT JOIN (
  SELECT SUM(t_regles.montant) AS all_regle,fournisseur_id FROM reglements AS t_regles
   GROUP BY t_regles.fournisseur_id 
  ) AS t_regles ON t_regles.fournisseur_id=fournis.id

  LEFT JOIN (
  SELECT SUM(docs.montant_net) AS mont_achat,fournisseur_id,type_doc FROM documents AS docs
  WHERE docs.type_doc=1 GROUP BY docs.fournisseur_id 
  ) AS docs ON docs.fournisseur_id=fournis.id

  LEFT JOIN (
    SELECT SUM(retours.montant_net) AS mont_retour,fournisseur_id,type_doc FROM documents AS retours
    WHERE retours.type_doc=14 GROUP BY retours.fournisseur_id 
    ) AS retours ON retours.fournisseur_id=fournis.id

  WHERE regles.id='$reglementId' 
  GROUP BY regles.id
  
  ''');
  return datas[0]; */
  return {};
}

//
Future<Map<String, dynamic>> detailReglementClient(String reglementId) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT regles.*,clients.denomination,clients.phone_mobil,clients.address_mail,
  COALESCE(docs.mont_achat,0)-COALESCE(t_regles.all_regle,0)+COALESCE(retours.mont_retour,0) 
  AS solde FROM reglements AS regles
  
  INNER JOIN clients ON clients.id=regles.client_id
  LEFT JOIN (
  SELECT SUM(t_regles.montant) AS all_regle,client_id FROM reglements AS t_regles
   GROUP BY t_regles.client_id 
  ) AS t_regles ON t_regles.client_id=clients.id

  LEFT JOIN (
  SELECT SUM(docs.montant_net) AS mont_achat,client_id,type_doc FROM documents AS docs
  WHERE docs.type_doc=2 GROUP BY docs.client_id 
  ) AS docs ON docs.client_id=clients.id

  LEFT JOIN (
    SELECT SUM(retours.montant_net) AS mont_retour,client_id,type_doc FROM documents AS retours
    WHERE retours.type_doc=23 GROUP BY retours.client_id 
    ) AS retours ON retours.client_id=clients.id

  WHERE regles.id='$reglementId' 
  GROUP BY regles.id
  
  ''');
  return datas[0]; */
  return {};
}

Future<Map<String, dynamic>> getDetailClient(String clientId) async {
 /*  final db = await DatabaseHelper.instance.database;
  var data = await db.rawQuery("""
  SELECT clients.*,
  COALESCE(docs.mont_achat,0)-COALESCE(t_regles.all_regle,0)-COALESCE(retours.mont_retour,0) AS solde 
  FROM clients

  LEFT JOIN (
  SELECT SUM(t_regles.montant) AS all_regle,client_id FROM reglements AS t_regles
   GROUP BY t_regles.client_id 
  ) AS t_regles ON t_regles.client_id=clients.id

  LEFT JOIN (
  SELECT SUM(docs.montant_net) AS mont_achat,client_id,type_doc FROM documents AS docs
  WHERE docs.type_doc=2 GROUP BY docs.client_id 
  ) AS docs ON docs.client_id=clients.id

  LEFT JOIN (
    SELECT SUM(retours.montant_net) AS mont_retour,client_id,type_doc FROM documents AS retours
    WHERE retours.type_doc=23 GROUP BY retours.client_id 
    ) AS retours ON retours.client_id=clients.id

  WHERE clients.id='$clientId' 
  GROUP BY clients.id
""");
  return data[0]; */
  return {};
}

//
Future<Map<String, dynamic>> getDetailFournisseur(String fournisseurId)async {
 /*  final db = await DatabaseHelper.instance.database;
  var data = await db.rawQuery("""
  SELECT fournisseurs.*,
  COALESCE(docs.mont_achat,0)-COALESCE(t_regles.all_regle,0)-COALESCE(retours.mont_retour,0) AS solde 
  FROM fournisseurs

  LEFT JOIN (
  SELECT SUM(t_regles.montant) AS all_regle,fournisseur_id FROM reglements AS t_regles
   GROUP BY t_regles.fournisseur_id 
  ) AS t_regles ON t_regles.fournisseur_id=fournisseurs.id

  LEFT JOIN (
  SELECT SUM(docs.montant_net) AS mont_achat,fournisseur_id,type_doc FROM documents AS docs
  WHERE docs.type_doc=1 GROUP BY docs.fournisseur_id 
  ) AS docs ON docs.fournisseur_id=fournisseurs.id

  LEFT JOIN (
    SELECT SUM(retours.montant_net) AS mont_retour,fournisseur_id,type_doc FROM documents AS retours
    WHERE retours.type_doc=14 GROUP BY retours.fournisseur_id 
    ) AS retours ON retours.fournisseur_id=fournisseurs.id

  WHERE fournisseurs.id='$fournisseurId' 
  GROUP BY fournisseurs.id
""");
  return data[0]; */
  return {};
}
Future<List<Map<String, dynamic>>> getMvtDetailFournisseur(String fournisseuId) async {
 /*  final db = await DatabaseHelper.instance.database;
  var data = await db.rawQuery("""
      SELECT Date_Mvt, montant, Reference, type, 
      CASE 
           WHEN balance < 0 THEN ABS(balance) 
           ELSE 0 
       END AS debit,
       CASE 
           WHEN balance > 0 THEN balance 
           ELSE 0 
       END AS credit,
       SUM(balance) OVER (ORDER BY Date_Mvt ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS solde
FROM (
    SELECT achats.created_at AS Date_Mvt, 
           achats.montant_net AS montant, 
           'Achat' AS type, achats.commentaire AS Reference,
           achats.montant_net AS balance
    FROM documents achats
    WHERE achats.type_doc = 1 AND achats.fournisseur_id = '$fournisseuId'

    UNION ALL

    SELECT avoirs.created_at AS Date_Mvt, 
           avoirs.montant_net AS montant, 
           'Avoir' AS type, avoirs.commentaire AS Reference,
           -avoirs.montant_net AS balance
    FROM documents avoirs
    WHERE avoirs.type_doc = 14 AND avoirs.fournisseur_id = '$fournisseuId'

    UNION ALL
    
    SELECT reg.created_at AS Date_Mvt, 
           reg.montant AS montant, 
           'Payment' AS type, reg.reference AS Reference,
           -reg.montant AS balance
    FROM reglements reg
    WHERE reg.fournisseur_id = '$fournisseuId'

) AS operations
ORDER BY Date_Mvt ASC;

""");

  return data; */
  return [];
}
//
Future<List<Map<String, dynamic>>> getMvtDetailClients(String clientId) async {
/*   final db = await DatabaseHelper.instance.database;
  var data = await db.rawQuery("""
      SELECT Date_Mvt, montant,Reference, type, 
      CASE 
           WHEN balance < 0 THEN ABS(balance) 
           ELSE 0 
       END AS debit,
       CASE 
           WHEN balance > 0 THEN balance 
           ELSE 0 
       END AS credit,
       SUM(balance) OVER (ORDER BY Date_Mvt ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS solde
FROM (
    SELECT vent.created_at AS Date_Mvt, 
           vent.montant_net AS montant, 
           'Vente' AS type, vent.commentaire AS Reference,
           vent.montant_net AS balance
    FROM documents vent
    WHERE vent.type_doc = 2 
      AND vent.client_id = '$clientId'

    UNION ALL

    SELECT avoirs.created_at AS Date_Mvt, 
           avoirs.montant_net AS montant, 
           'Avoir' AS type, avoirs.commentaire AS Reference,
           -avoirs.montant_net AS balance
    FROM documents avoirs
    WHERE avoirs.type_doc = 23 AND avoirs.client_id = '$clientId'

    UNION ALL
    
    SELECT reg.created_at AS Date_Mvt, 
           reg.montant AS montant, 
           'Payment' AS type, reg.reference AS Reference,
           -reg.montant AS balance
    FROM reglements reg
    WHERE reg.client_id = '$clientId'
) AS operations
ORDER BY Date_Mvt ASC;

""");

  return data; */
   return [];
}

//get by id
Future<Map<String, dynamic>> constantById(String table, String id) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
    SELECT * FROM $table WHERE id='$id'
''');
  return datas[0]; */
   return {};
}

Future<Map<String, dynamic>> caisseByCode(String table, String code) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
    SELECT * FROM $table WHERE code='$code'
''');
  return datas[0]; */
   return {};
}

////////////// all select
Future<List<Map<String, dynamic>>> getAlls(String table) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(''' SELECT * FROM $table ''');
  return datas; */
   return [];
}

//get datas
Future<List<Map<String, dynamic>>> documentAll(
  int offset, {
  required int type,
}) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
  SELECT documents.*,fournisseurs.denomination AS fournisseur, 
  COALESCE(t_regle_docs.t_montant_doc,0) AS paye, 
  (documents.montant_net - COALESCE(t_regle_docs.t_montant_doc,0)) AS reste
  FROM documents 
  INNER JOIN fournisseurs ON fournisseurs.id=documents.fournisseur_id

  LEFT JOIN (
    SELECT document_id, SUM(montant) AS t_montant_doc
    FROM reglement_documents
    GROUP BY document_id
  ) AS t_regle_docs ON t_regle_docs.document_id=documents.id

  WHERE type_doc=$type
  GROUP BY documents.id 
  ORDER BY documents.document_num DESC
  LIMIT 25 OFFSET $offset
''');
  return datas; */
   return [];
}

//get datas
Future<List<Map<String, dynamic>>> documentSearch(
  String search, {
  required int type,
}) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
  SELECT documents.*,fournisseurs.denomination AS fournisseur, SUM(DISTINCT reglements.montant) AS paye, 
  (documents.montant_net - COALESCE(SUM(DISTINCT reglements.montant),0)) AS reste
  FROM documents 
  INNER JOIN fournisseurs ON fournisseurs.id=documents.fournisseur_id
  LEFT JOIN reglements ON reglements.document_id=documents.id
  WHERE type_doc=$type AND 
  (fournisseurs.denomination LIKE '%$search%' OR documents.document_num LIKE '%$search%'
   OR documents.montant_net LIKE '%$search%' OR documents.document_date LIKE '%$search%')
  GROUP BY documents.id 
  ORDER BY documents.document_num DESC
  LIMIT 25
''');
  return datas; */
   return [];
}

//
Future<String> getCompagnyId() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getStringList("compagny") != null
      ? pref.getStringList("compagny")![0]
      : "";
}

Future<String> getBoutiqueId() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getStringList("user") != null
      ? pref.getStringList("user")![3]
      : "";
}

Future<String> getlastSync() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getString("last_sync") != null
      ? pref.getString("last_sync")!
      : "";
}

Future<String> getdepotDefautId() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getString("depotId")??"";
}
//get
Future<String> getCaisseDefautId() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getString("caisse_id")??"";
}
Future<String> getModePaiementDefautId() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getString("modePaimentID")??"";
}

Future<double> getCompagnyTva() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return double.parse(pref.getStringList("compagny")![1]);
}

Future<double> getCompagnyAirsi() async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  return double.parse(pref.getStringList("compagny")![2]);
}


//get datas
Future<List<Map<String, dynamic>>> attenteDocuments() async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
  SELECT documents.*,clients.denomination AS client FROM documents 
  INNER JOIN clients ON clients.id=documents.client_id
  WHERE attente=1
  GROUP BY documents.id 
  ORDER BY documents.document_num DESC
''');
  return datas; */
   return [];
}

//format data
Document documentFormat(Map<String, dynamic> doc) {
  return Document(
    id: doc['id'],
    user_id: doc['user_id'],
    document_num: doc['document_num'],
    fournisseur_id: doc['fournisseur_id'],
    client_id: doc['client_id'],
    document_date: doc['document_date'],
    depot_id: doc['depot_id'],
    montant_airsi: doc['montant_airsi'],
    montant_tva: doc['montant_tva'],
    montant_net: doc['montant_net'],
    montant_ttc: doc['montant_ttc'],
    boutique_id: doc['boutique_id'],
  );
}

//format data
Reglement reglementFormat(Map<String, dynamic> regle) {
  return Reglement(
    id: regle['id'],
    client_id: regle['client_id'],
    boutique_id: regle['boutique_id'],
    fournisseur_id: regle['fournisseur_id'],
    user_id: regle['user_id'].toString(),
    document_id: regle['document_id'],
    caisse_id: regle['caisse_id'],
    reglement_num: regle['reglement_num'],
    reglement_date: regle['reglement_date'],
    montant: regle['montant'],
    mode_paiement_id: regle['mode_paiement_id'],
    synchronise: 0,
  );
}

//get created_at
String getCreatedAt() {
  DateTime selectedDate = DateTime.now();
  return '${selectedDate.year}-${selectedDate.month >= 10 ? selectedDate.month : '0${selectedDate.month}'}-'
      '${selectedDate.day >= 10 ? selectedDate.day : '0${selectedDate.day}'}';
}

//
Future<void> confirmeTable(
  BuildContext context,
  String table,
  String id,
  Function loadData,
) async {
  return showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Confirmation"),
        content: Text("Voulez vous supprimer cet élément"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, 'Non');
            },
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () async {
              tableDelete(table, id);
              loadData();
              Navigator.pop(context, 'Oui');
            },
            child: const Text('Oui'),
          ),
        ],
      );
    },
  );
}

//data by default
Future<void> storeDataDefault(Compagny comp, Boutique boutiq) async {
  ////
  var depot = Depot(
    id: Uuid().v4(),
    code: 'D0001',
    name: 'DEPÔT DE PRINCIPAL',
    boutique_id: boutiq.id!,
    defaut: 1,
    synchronise: 0,
  );
  await constantInsert(depot, 'depots');

  ///
  var four = Client(
    id: Uuid().v4(),
    code: "0001",
    denomination: "Client comptoir",
    nb_commerce: "000000",
    nb_contribuable: "000000",
    address_phy: "",
    boite_postale: "",
    phone_fix: "0",
    phone_mobil_1: "0000000",
    faxe: "0000000",
    defaut: 0,
    boutique_id: boutiq.id!,
    address_mail: "000000",
    synchronise: 0,
  );
  await constantInsert(four, "clients");
  var famil = Famille(
    id: Uuid().v4(),
    compagny_id: comp.id,
    code: '0000',
    name: "Defaut",
    synchronise: 0,
  );
  await constantInsert(famil, "familles");
  var sousF = SousFamille(
    id: Uuid().v4(),
    code: "SOUS0001",
    name: "Defaut",
    famille_id: famil.id,
    synchronise: 0,
  );
  await constantInsert(sousF, "sous_familles");

  //marques
  var marque = Marque(
    id: Uuid().v4(),
    compagny_id: comp.id,
    code: "00001",
    name: "Défaut",
    synchronise: 0,
  );
  await constantInsert(marque, "marques");
  //marques
  var unite = Unite(
    id: Uuid().v4(),
    compagny_id: comp.id,
    code: "00001",
    name: "U",
    synchronise: 0,
  );
  await constantInsert(unite, "unites");
  //caisses
  var caisse = Caisse(
    id: Uuid().v4(),
    code: "C001",
    name: "CAISSE BOUTIQUE",
    boutique_id: boutiq.id!,
    statut: 0,
    synchronise: 0,
  );
  await constantInsert(caisse, "caisses");
  //
  var mode = ModePaiement(
    id: Uuid().v4(),
    name: "ESPECE",
    compagny_id: comp.id,
    synchronise: 0,
  );
  await constantInsert(mode, "mode_paiements");
  //

  SharedPreferences pref = await SharedPreferences.getInstance();
  pref.setStringList("compagny", [
    comp.id!,
    comp.taux_tva.toString(),
    comp.taux_airsi.toString(),
  ]);
  pref.setStringList('boutique', [boutiq.id!, boutiq.name!, boutiq.code!]);
  var typeD = TypeDepense(
    id: Uuid().v4(),
    code: "D0000",
    name: "Charge fixe",
    boutique_id: boutiq.id!,
    synchronise: 0,
  );
  await constantInsert(typeD, 'type_depenses');
  await pref.setInt("saleNegative", 0);

  //
 await pref.setString("uniteId", unite.id!);
 await pref.setString("marqueId", marque.id!);
 await pref.setString("sousFamilleId", sousF.id!);
}

//
Future<Uint8List> getImageBytes(File imageFile) async {
  // Read the image file as bytes
  List<int> imageBytes = await imageFile.readAsBytes();

  // Convert the list of integers to Uint8List
  Uint8List uint8List = Uint8List.fromList(imageBytes);

  return uint8List;
}

//change price ponderer
void changePriceAchact(
  String articleId,
  double priceBuy,
  double priceSeller,
  double qtyRecu,
) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
    SELECT arts.id, prices.price_buy, prices.price_seller, 
    COALESCE(lignes.stock,0) AS stock FROM articles arts
    LEFT JOIN (
      SELECT article_id, SUM(qte_mvt_stock) AS stock FROM ligne_documents
      GROUP BY ligne_documents.id
    ) AS lignes ON lignes.article_id=arts.id
     INNER JOIN article_boutiques AS prices ON prices.article_id=arts.id
    WHERE arts.id='$articleId' AND (prices.price_buy!=$priceBuy OR prices.price_seller!=$priceSeller)
    GROUP BY arts.id
  ''');
  if (datas.isNotEmpty) {
    double stock = double.parse(datas.first['stock'].toString());
    var newPBuy =
        (stock * (datas.first['price_buy'] as double) + qtyRecu * priceBuy) /
        (stock + qtyRecu);
    var newPSale =
        (stock * (datas.first['price_seller'] as double) +
            qtyRecu * priceSeller) /
        (stock + qtyRecu);
    await db.update(
      'article_boutiques',
      {
        'price_buy': newPBuy.toStringAsFixed(2),
        'price_seller': newPSale.toStringAsFixed(2),
      },
      where: 'article_id=?',
      whereArgs: [articleId],
    );
  } */
}

//
Future<void> storeStock(
  String articleId,
  double stock,
  double priceBuy,
  double priceSeller, {
  String depotId = "",
}) async {
  SharedPreferences pref = await SharedPreferences.getInstance();
  var getPref = pref.getString("docInvId");
  if (getPref == null) {
    var doc = Document(
      id: const Uuid().v4(),
      document_num: await documentNum('MVE'),
      type_doc: 31,
      nombre_article: 0,
      fournisseur_id: "0",
      client_id: "0",
      user_id: await getUserId(),
      document_date: await getDateNow(),
      depot_id: depotId.isEmpty ? await getdepotDefautId() : depotId,
      boutique_id: await getBoutiqueId(),
      synchronise: 0,
    );
    await documentInsert(doc);
    await pref.setString("docInvId", doc.id!);
    getPref = pref.getString("docInvId")!;
  }
  var ligneD = LigneDocument(
    document_id: getPref,
    id: const Uuid().v4(),
    article_id: articleId,
    qte: stock,
    prix_achat_ttc: priceBuy,
    prix_vente_ttc: priceSeller,
    qte_mvt_stock: stock,
    synchronise: 0,
  );
  await ligneDocumentInsert(ligneD);
}

//
//store inventor
void storeInventorStock(String docId, String articleId, double stock) async {
  var ligneD = LigneDocument(
    document_id: docId,
    id: const Uuid().v4(),
    article_id: articleId,
    qte: stock,
    qte_mvt_stock: 0,
    synchronise: 0,
    qte_last_stock: await articleStockId(articleId),
  );
  await ligneDocumentInsert(ligneD);
}
//get doc

//
Future<String> uploadImage() async {
  FilePickerResult? result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['png', 'jpg', 'svg', 'jpeg'],
  );

  if (result != null) {
    PlatformFile file = result.files.first;

    return file.path!;
  } else {
    return "";
  }
}

Future<String?> getFolderPathFromUser() async {
  final result = await FilePicker.platform.getDirectoryPath();
  return result;
}

Future<String> get localPath async {
  final directory = await getApplicationDocumentsDirectory();
  return directory.path;
}

Future<File> localFile(String filename) async {
  final path = await localPath;
  return File('$path/$filename');
}

Future<void> writeFileExcel(Excel excel, String filename) async {
  final path = await getFolderPathFromUser();
  if (path != null) {
    final filene = File('$path/$filename');
    filene.writeAsBytes(excel.encode()!);
  }
}

//get date
Future<List<String>> selectDate(BuildContext context) async {
  List<String> result = [];
  DateTime selectedDate = DateTime.now();
  final DateTime? picked = await showDatePicker(
    context: context,
    initialDate: selectedDate,
    firstDate: DateTime(2000),
    lastDate: DateTime(2101),
    //locale: const Locale('fr', 'FR'), // Set the locale to French
  );
  if (picked != null && picked != selectedDate) {
    var dateEng =
        '${selectedDate.year}-${selectedDate.month >= 10 ? selectedDate.month : '0${selectedDate.month}'}-'
        '${selectedDate.day >= 10 ? selectedDate.day : '0${selectedDate.day}'}';
    result.add(dateEng);
    var dateText =
        '${selectedDate.day}/${selectedDate.month > 9 ? selectedDate.month : '0${selectedDate.month}'}/${selectedDate.year}';
    result.add(dateText);
  }
  return result;
}

Future<dynamic> navigation(Widget routePage,BuildContext context){
return  Navigator.of(context).push(MaterialPageRoute(builder: (builder)=>routePage));
}
//get device current
Future<String>getDevise()async{
  SharedPreferences pref = await SharedPreferences.getInstance();
  return pref.getString("devise")??"";
}