import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:whataa/api/api_url.dart';
import 'package:whataa/api/helper_function.dart';
import 'package:whataa/models/document.dart';

Future<List<Map<String, dynamic>>> clientPaginate(
  int offset,
  String search,
) async {
  List<Map<String, dynamic>> data = [];
  try {
    final resp = await http.get(
      Uri.parse("$clientURL?offset=${offset.toString()}&search=$search"),
      headers: await headerCustom(),
    );
    print(resp.body);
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

  /*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
  SELECT clients.*, count_documents.nb_document AS nb_document,
    COALESCE(t_documents.montant_net,0) - COALESCE(t_reglements.montant,0)-
    COALESCE(retours.sum_retour,0) AS solde 

  FROM clients 
    LEFT JOIN (
    SELECT COUNT(*) AS nbId, client_id, SUM(montant_net) AS montant_net FROM documents
    WHERE documents.type_doc = 2
    GROUP BY client_id
  ) AS t_documents ON t_documents.client_id=clients.id 

LEFT JOIN (
    SELECT client_id, SUM(montant_net) AS sum_retour FROM documents retours
    WHERE retours.type_doc = 23
    GROUP BY client_id
  ) AS retours ON retours.client_id=clients.id 

  LEFT JOIN (
    SELECT client_id, SUM(montant) AS montant
    FROM reglements
    GROUP BY client_id
  ) AS t_reglements ON t_reglements.client_id=clients.id 

  LEFT JOIN (
      SELECT client_id, COUNT(*) AS nb_document 
      FROM documents
      GROUP BY client_id
    ) AS count_documents ON count_documents.client_id=clients.id 

  WHERE code LIKE '%$search%' OR ( denomination LIKE '%$search%' OR phone_mobil LIKE '%$search%')
  GROUP BY clients.id
ORDER BY clients.code DESC
  LIMIT 25 OFFSET $offset 
    ''');
  return datas; */
}

Future<List<Map<String, dynamic>>> clientAll() async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
SELECT * FROM clients 
''');
  return datas; */
  return [];
}

Future<List<Map<String, dynamic>>> caisseAll() async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
  SELECT * FROM caisses 
''');
  return datas; */
  return [];
}

// client facture impayer exists
Future<List<Map<String, dynamic>>> clientFactureImpayer() async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
SELECT * FROM clients 

''');
  return datas; */
  return [];
}

//get by id
Future<Map<String, dynamic>> clientBy(String id) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT * FROM clients WHERE id='$id'
''');
  return datas[0]; */
  return {};
}

//doc customer
Future<List<Map<String, dynamic>>> documentClientByType(
  int offset, {
  required int type,
}) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT documents.*,clients.denomination AS client, COALESCE(t_regle_docs.t_montant_doc,0) AS paye, 
  (documents.montant_net - COALESCE(t_regle_docs.t_montant_doc,0)) AS reste
  FROM documents 
  INNER JOIN clients ON clients.id=documents.client_id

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

//doc stock
Future<List<Map<String, dynamic>>> documentStockByType(
  int offset, {
  required int type,
}) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT documents.*, COALESCE(SUM(ligne_documents.qte_mvt_stock),0) AS qte_stock
  FROM documents 
  LEFT JOIN ligne_documents ON ligne_documents.document_id=documents.id
  WHERE type_doc=$type AND nombre_article!=0
  GROUP BY documents.id 
  ORDER BY documents.document_num DESC
  LIMIT 25 OFFSET $offset
''');
  return datas; */
  return [];
}

Future<List<Map<String, dynamic>>> documentInventaire(int offset) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT documents.*, COALESCE(SUM(ligne_documents.qte_last_stock),0) AS stock,
   COALESCE(SUM(ligne_documents.qte),0) AS inventaire
  FROM documents 
  LEFT JOIN ligne_documents ON ligne_documents.document_id=documents.id
  WHERE type_doc=33
  GROUP BY documents.id 
  ORDER BY documents.document_num DESC
  LIMIT 25 OFFSET $offset
''');
  return datas; */
  return [];
}

//download inventaire
Future<List<Map<String, dynamic>>> documentInventaireById(String docId) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT art.code_bar AS codeBar,art.name AS designation,
  prices.price_buy AS buy, prices.price_seller AS seller,
  ligne_documents.qte_last_stock AS stock,
  ligne_documents.qte AS inventaire,
  ligne_documents.qte_last_stock-ligne_documents.qte AS ecart
  FROM documents doc
  LEFT JOIN ligne_documents ON ligne_documents.document_id=doc.id
  LEFT JOIN articles art ON ligne_documents.article_id=art.id
  INNER JOIN article_boutiques AS prices ON prices.article_id=art.id
  WHERE doc.id='$docId'
  GROUP BY art.id 
''');
  return datas; */
  return [];
}

//stock current
Future<List<Map<String, dynamic>>> stockCurrent(
  String dateStock,
  String depotId,
) async {
  /*   final comparator = depotId.isNotEmpty ? '=' : '!=';
  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT art.code_bar AS codeBar,art.name AS designation,
  prices.price_buy AS buy, prices.price_seller AS seller,
  COALESCE(ligne_documents.stock,0) AS stock
  FROM articles art
  LEFT JOIN (
    SELECT ligne_documents.id,article_id, SUM(qte_mvt_stock) AS stock FROM ligne_documents
    INNER JOIN documents ON documents.id=ligne_documents.document_id
    WHERE documents.depot_id$comparator'$depotId'
    GROUP BY article_id
  ) AS ligne_documents ON ligne_documents.article_id=art.id
  INNER JOIN article_boutiques AS prices ON prices.article_id=art.id
  GROUP BY art.id 
''');

  return datas; */
  return [];
}

//mvt stock by article
Future<List<Map<String, dynamic>>> mvtStockByArticle(String artId) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT art.name AS designation, art.code_bar AS codeBar, lignes.qte_mvt_stock AS stock,
    doc.document_date as docDate, doc.document_num as docNum,
    SUM(lignes.qte_mvt_stock) OVER (
        PARTITION BY lignes.article_id 
        ORDER BY lignes.id
    ) AS stockProgressif,
  doc.type_doc AS type
  FROM ligne_documents lignes
  LEFT JOIN  articles art ON lignes.article_id=art.id
  INNER JOIN  documents doc ON lignes.document_id=doc.id
  WHERE art.id="$artId" AND lignes.qte_mvt_stock!=0
  GROUP BY lignes.id
''');
  return datas; */
  return [];
}

//get article is no exist to inventory
Future<List<String>> articleIdInventory(String docId) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT lig_doc.article_id AS artId
  FROM ligne_documents lig_doc
  WHERE document_id='$docId'
''');
  return datas.isNotEmpty
      ? datas.map((ligne) => ligne['artId'] as String).toList()
      : []; */
  return [];
}

Future<List<String>> articleIdInventoryNoExists(String docId) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT arts.id AS artId
  FROM articles arts
  WHERE artId NOT IN (
      SELECT lig_doc.article_id
      FROM ligne_documents lig_doc
      WHERE document_id='$docId'
  )
''');
  return datas.isNotEmpty
      ? datas.map((ligne) => ligne['artId'] as String).toList()
      : []; */
  return [];
}

//stock doc
Future<Map<String, dynamic>> documentStockById({
  required String documentId,
}) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT documents.*,COALESCE(SUM(ligne_documents.qte),0) AS qte_stock
  FROM documents
  LEFT JOIN ligne_documents ON ligne_documents.document_id=documents.id
  WHERE documents.id='$documentId' GROUP BY documents.id
''');
  return datas[0]; */
  return {};
}

//doc stock
Future<List<Map<String, dynamic>>> documentStockBySearch({
  required int type,
  required String search,
}) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
  SELECT documents.*, COALESCE(SUM(ligne_documents.qte_mvt_stock),0) AS qte_stock
  FROM documents 
  LEFT JOIN ligne_documents ON ligne_documents.document_id=documents.id
  WHERE type_doc=$type AND (documents_num LIKE '%$search%' OR documents_date LIKE '%$search%')
  GROUP BY documents.id 
  ORDER BY documents.document_num DESC
  LIMIT 25 
''');
  return datas; */
  return [];
}

//get datas clients
Future<List<Map<String, dynamic>>> documentClientSearch(
  String search, {
  required int type,
}) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
  SELECT documents.*,clients.denomination AS client, SUM(DISTINCT reglements.montant) AS paye, 
  (documents.montant_net - COALESCE(SUM(DISTINCT reglements.montant),0)) AS reste
  FROM documents 
  INNER JOIN clients ON clients.id=documents.client_id
  LEFT JOIN reglements ON reglements.document_id=documents.id
  WHERE type_doc=$type AND 
  (clients.denomination LIKE '%$search%' OR documents.document_num LIKE '%$search%'
   OR documents.montant_net LIKE '%$search%' OR documents.document_date LIKE '%$search%')
  GROUP BY documents.id 
  ORDER BY documents.document_num DESC
  LIMIT 25
''');
  return datas; */
  return [];
}

//doc by id
Future<List<dynamic>> documentClientById({required String documentId}) async {
  Map<String, dynamic> docs = {};
  List<Map<String, dynamic>> lignes = [];
  try {
    final resp = await http.get(
      Uri.parse(docByIdURL + documentId),
      headers: await headerCustom(),
    );
     //print(resp.body);
    if (resp.statusCode == 200) {
      final dataDecode = utf8.decode(resp.bodyBytes);
      docs = (jsonDecode(dataDecode)["document"] as Map<String, dynamic>);
      lignes =
          (jsonDecode(dataDecode)["lignes"] as List)
              .map((e) => e as Map<String, dynamic>)
              .toList();
    }
  } catch (e) {
    print(e.toString());
  }
  return [docs, lignes];
}

//
//facture by provider
Future<List<Map<String, dynamic>>> documentByClient({
  required String clientId,
}) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT documents.*,SUM(reglements.montant) AS paye, documents.montant_net-COALESCE(SUM(reglements.montant),0) AS reste
  FROM documents 
  LEFT JOIN reglements ON reglements.document_id=documents.id
  WHERE documents.client_id='$clientId' AND documents.type_doc=2
  GROUP BY documents.id
  HAVING reste>0
''');
  return datas; */
  return [];
}

//
Future<String> lastIdReglement(
  String prefix, {
  clientId = "=",
  fournisseurId = "=",
}) async {
  var ints = await lastReglement(clientId, fournisseurId);
  return '$prefix${ints.toString().padLeft(6, '0')}';
}

//get last
Future<int> lastReglement(String clientId, fournisseurId) async {
  /*   final db = await DatabaseHelper.instance.database;
  var count = await db.rawQuery(
      ''' SELECT COUNT(*) AS counts FROM reglements WHERE client_id $clientId '' 
  OR fournisseur_id $fournisseurId '' ''');
  return int.parse(count[0]['counts'].toString()) + 1; */
  return 0;
}

//
Future<List<DetailDocument>> documentClientByTypeEdition({
  required int typeDoc,
  required String startDate,
  required String endDate,
  required String clientId,
}) async {
  /*   final db = await DatabaseHelper.instance.database;
  String comparator = clientId != "" ? "=" : "!=";
  var datas = await db.rawQuery('''
  SELECT documents.*,documents.id AS document_id,clients.denomination,SUM(ligne_documents.montant_net) AS mont_ht, 
  documents.montant_net-COALESCE(SUM(reglements.montant),0) AS reste
  FROM documents INNER JOIN clients ON clients.id=documents.client_id
  LEFT JOIN ligne_documents ON ligne_documents.document_id=documents.id
  LEFT JOIN reglements ON reglements.document_id=documents.id
  WHERE  clients.id $comparator ? AND documents.type_doc=? AND documents.document_date BETWEEN ? AND ? GROUP BY documents.id
''', [clientId, typeDoc, startDate, endDate]);
  // Use Future.wait to wait for all ligneDocumentByDocument calls to complete
  var ligneDocumentFutures = datas.map((data) {
    return ligneDocumentByDocument(documentId: data["document_id"].toString());
  });

  List<List<LigneDocCu>> lignesList = await Future.wait(ligneDocumentFutures);

  return List.generate(datas.length, (index) {
    return DetailDocument(
        fournisseur: datas[index]["denomination"].toString(),
        document_num: datas[index]["document_num"].toString(),
        document_date: datas[index]["document_date"].toString(),
        mont_ht: datas[index]["mont_ht"] != null
            ? datas[index]["mont_ht"] as double
            : 0,
        montant_remise: datas[index]["montant_remise"] as double,
        montant_airsi: datas[index]["montant_airsi"] as double,
        montant_tva: datas[index]["montant_tva"] as double,
        montant_net: datas[index]["montant_net"] as double,
        lignes: lignesList[index]);
  }); */
  return [];
}

Future<List<DetailDocument>> documentClientImpayer({
  required String startDate,
  required String endDate,
  required String clientId,
}) async {
  /*   final db = await DatabaseHelper.instance.database;
  String comparator = clientId != "" ? "=" : "!=";
  var datas = await db.rawQuery('''
  SELECT documents.*,documents.id AS document_id,clients.denomination,SUM(ligne_documents.montant_net) AS mont_ht, 
  documents.montant_net-COALESCE(SUM(reglements.montant),0.0) AS reste, COALESCE(SUM(reglements.montant),0.0) AS paye
  FROM documents INNER JOIN clients ON clients.id=documents.client_id
  LEFT JOIN ligne_documents ON ligne_documents.document_id=documents.id
  LEFT JOIN reglements ON reglements.document_id=documents.id
  WHERE type_doc=2 AND  clients.id $comparator ? AND documents.document_date BETWEEN ? AND ? GROUP BY documents.id
  HAVING reste>0
''', [clientId, startDate, endDate]);
  // Use Future.wait to wait for all ligneDocumentByDocument calls to complete
  var ligneDocumentFutures = datas.map((data) {
    return ligneDocumentByDocument(documentId: data["document_id"].toString());
  });

  List<List<LigneDocCu>> lignesList = await Future.wait(ligneDocumentFutures);

  return List.generate(datas.length, (index) {
    return DetailDocument(
        fournisseur: datas[index]["denomination"].toString(),
        document_num: datas[index]["document_num"].toString(),
        document_date: datas[index]["document_date"].toString(),
        mont_ht: datas[index]["mont_ht"] != null
            ? datas[index]["mont_ht"] as double
            : 0,
        montant_remise: datas[index]["montant_remise"] as double,
        montant_airsi: datas[index]["montant_airsi"] as double,
        montant_tva: datas[index]["montant_tva"] as double,
        montant_net: datas[index]["montant_net"] as double,
        paye: datas[index]["paye"] as double,
        reste: datas[index]["reste"] as double,
        lignes: lignesList[index]);
  }); */
  return [];
}

// client default
Future<Map<String, dynamic>> clientDefault() async {
  /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT clients.id AS clientId, denomination  FROM clients 
  ''');
  return datas[0]; */
  return {};
}

Future<List<Map<String, dynamic>>> clientComptoirs(String search) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT * FROM clients WHERE code LIKE '%$search%' OR denomination LIKE '%$search%'
  ''');
  return datas; */
  return [];
}

//
Future<Map<String, dynamic>> clientById(String id) async {
  /*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT client.*, SUM(COALESCE(t_documents.montant_net,0)) - COALESCE(ABS(SUM(t_reglements.montant)),0) AS solde
FROM clients client
 LEFT JOIN (
    SELECT client_id, SUM(montant_net) AS montant_net FROM documents
    WHERE documents.type_doc = 2
    GROUP BY client_id
  ) AS t_documents ON t_documents.client_id=client.id 

  LEFT JOIN (
    SELECT client_id, SUM(montant) AS montant
    FROM reglements
    GROUP BY client_id
  ) AS t_reglements ON t_reglements.client_id=client.id 

WHERE client.id='$id'
''');
  return datas[0]; */
  return {};
}

////client
Future<List<Map<String, dynamic>>> mvtClientAll(int offset) async {
  /* final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
  SELECT reglements.*,clients.denomination AS client, caisses.name AS caisse,
  mode_paiements.name AS modePay
  FROM reglements 
  INNER JOIN clients ON clients.id=reglements.client_id
  INNER JOIN caisses ON reglements.caisse_id=caisses.id
  INNER JOIN mode_paiements ON reglements.mode_paiement_id=mode_paiements.id
  WHERE reglements.client_id != '' AND reglements.document_id=''
  GROUP BY reglements.id 
  ORDER BY reglements.reglement_num DESC
  LIMIT 25 OFFSET $offset
''');
  return datas; */
  return [];
}
