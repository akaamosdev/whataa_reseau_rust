import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<int> familleInsert(model, String table) async {
 /*  final db = await DatabaseHelper.instance.database;
  return db.insert(
    table,
    model.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

//updated
Future<int> familleUpdate(famille, String table) async {
/*   final db = await DatabaseHelper.instance.database;
  return db.update(
    table,
    famille.toMap(),
    where: 'id=?',
    whereArgs: [famille.id],
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

Future<int> updateColumnn(
    Map<String, dynamic> columns, String table, String id) async {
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
    Map<String, dynamic> columns, String table, String id) async {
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
Future<List<Map<String, dynamic>>> famillePaginate() async {
  /* final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
 SELECT familles.*
  , sous_familles.id AS sousfamille
  FROM familles
  LEFT JOIN sous_familles ON sous_familles.famille_id=familles.id
    ''');
  return datas; */
   return [];
}

Future<List<Map<String, dynamic>>> sousFamilles() async {
  /* final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
 SELECT sous_familles.*, articles.id AS artId, familles.name AS famille FROM sous_familles
 INNER JOIN familles ON familles.id=sous_familles.famille_id
LEFT JOIN articles ON articles.sous_famille_id=sous_familles.id
GROUP BY sous_familles.id
  ''');
  return datas; */
   return [];
}

Future<List<Map<String, dynamic>>> marques() async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT marques.*, articles.id AS artId FROM marques
LEFT JOIN articles ON articles.marque_id=marques.id
GROUP BY marques.id
  ''');
  return datas; */
   return [];
}

Future<List<Map<String, dynamic>>> unites() async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT unites.*, articles.id AS artId FROM unites
LEFT JOIN articles ON articles.unite_id=unites.id
GROUP BY unites.id
  ''');
  return datas; */
   return [];
}

//get element byId
Future<Map<String, dynamic>> familleById(String table, var id) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(''' SELECT * FROM $table WHERE id='$id' ''');
  return datas[0]; */
   return {};
}

//get last
Future<int> lastId(String table) async {
/*   final db = await DatabaseHelper.instance.database;
  var count = await db.rawQuery(''' SELECT COUNT(*) AS counts FROM $table ''');
  return int.parse(count[0]['counts'].toString()) + 1; */
   return 0;
}
