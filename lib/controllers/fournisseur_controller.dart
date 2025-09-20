import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:whataa/models/fournisseur.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<int> fournisseurInsert(Fournisseur fournisseur) async {
  /* final db = await DatabaseHelper.instance.database;
  return db.insert(
    "fournisseurs",
    fournisseur.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

//update
Future<int> fournisseurUpdate(Fournisseur fournisseur) async {
 /*  final db = await DatabaseHelper.instance.database;
  return db.update(
    "fournisseurs",
    fournisseur.toMap(),
    where: 'id=?',
    whereArgs: [fournisseur.id],
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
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

Future<List<Map<String, dynamic>>> fournisseurPaginate(int offset) async {
  /* final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT fournisseurs.*, count_documents.nb_document AS nb_document,
  COALESCE(SUM(t_documents.montant_net),0) - COALESCE(SUM(t_reglements.montant),0) -
  COALESCE(SUM(avoir_documents.sum_avoir),0) AS solde 

  FROM fournisseurs 
  LEFT JOIN (
    SELECT fournisseur_id, SUM(montant_net) AS montant_net
    FROM documents
    WHERE type_doc = 1
    GROUP BY fournisseur_id
  ) AS t_documents ON t_documents.fournisseur_id=fournisseurs.id 

  LEFT JOIN (
    SELECT fournisseur_id, SUM(montant_net) AS sum_avoir
    FROM documents
    WHERE type_doc = 14
    GROUP BY fournisseur_id
  ) AS avoir_documents ON avoir_documents.fournisseur_id=fournisseurs.id 

   LEFT JOIN (
    SELECT fournisseur_id, COUNT(*) AS nb_document 
    FROM documents
    GROUP BY fournisseur_id
  ) AS count_documents ON count_documents.fournisseur_id=fournisseurs.id 

  LEFT JOIN (
    SELECT fournisseur_id, SUM(montant) AS montant
    FROM reglements
    GROUP BY fournisseur_id
  ) AS t_reglements ON t_reglements.fournisseur_id=fournisseurs.id 
  
  GROUP BY fournisseurs.id
  LIMIT 25 OFFSET $offset
''');
  return datas; */
   return [];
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
