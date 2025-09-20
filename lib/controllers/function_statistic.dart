import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:whataa/controllers/user_controller.dart';
import 'package:whataa/data_helpers/dbase_second.dart';

//count table
Future<Map<String, dynamic>> countTable(String table) async {
  /* final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT COUNT(*) AS countT FROM $table
''');
  return datas[0]; */
   return {};
}

//count table
Future<Map<String, dynamic>> expenseMonth() async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT SUM(montant) AS depense, strftime('%m', date_depense) AS date_dep FROM depenses
WHERE strftime('%Y-%m', date_depense) = strftime('%Y-%m', 'now')
''');
  return datas[0]; */
  return {};
}

Future<Map<String, dynamic>> buysMonth() async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT COALESCE(SUM(montant_net),0) AS achat FROM documents
WHERE type_doc=1 AND strftime('%Y-%m', document_date) = strftime('%Y-%m', 'now')
''');
  return datas[0]; */
  return {};
}

Future<Map<String, dynamic>> salesMonth() async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT COALESCE(SUM(montant_net),0) AS vente FROM documents
WHERE type_doc=2 AND strftime('%Y-%m', document_date) = strftime('%Y-%m', 'now')
''');
  return datas[0]; */
  return {};
}

//count table
Future<Map<String, dynamic>> stocksGlobal() async {
  /* final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT SUM(qte_mvt_stock) AS stock FROM ligne_documents
''');
  return datas[0]; */
  return {};
}

//count table
Future<List<double>> caStocks() async {
  /* final db = await DatabaseHelper.instance.database;
  var caAchat = await db.rawQuery('''
    SELECT SUM(qte_mvt_stock * prices.price_buy) AS ca_achat FROM ligne_documents
    LEFT JOIN articles arts ON arts.id=ligne_documents.article_id
    INNER JOIN article_boutiques AS prices ON prices.article_id=arts.id
''');
  //
  var caVente = await db.rawQuery('''
SELECT SUM(qte_mvt_stock * prices.price_seller) AS ca_vente FROM ligne_documents
LEFT JOIN articles arts ON arts.id=ligne_documents.article_id
INNER JOIN article_boutiques AS prices ON prices.article_id=arts.id
''');
  var achat =
      caAchat[0]['ca_achat'] != null
          ? double.parse(caAchat[0]['ca_achat'].toString())
          : 0.0;
  var vente =
      caVente[0]['ca_vente'] != null
          ? double.parse(caVente[0]['ca_vente'].toString())
          : 0.0;
  var marge = vente - achat;
  return [achat, vente, marge]; */
  return [0,0,0];
}

Future<double> detteFournisseurs() async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT COALESCE(SUM(doc.montant_net),0) dette FROM documents doc
WHERE doc.type_doc=1 

''');
  var regle = await db.rawQuery('''
SELECT COALESCE(SUM(reg.montant),0) AS regle FROM reglements reg
WHERE reg.fournisseur_id !=''

''');

  return (double.parse(datas[0]["dette"].toString()) -
      double.parse(regle[0]["regle"].toString())); */
      return 0;
}

//
Future<double> creanceClients() async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT COALESCE(SUM(doc.montant_net),0) dette FROM documents doc
WHERE doc.type_doc=2 
''');
  var regle = await db.rawQuery('''
SELECT COALESCE(SUM(reg.montant),0) AS regle FROM reglements reg
WHERE reg.client_id !=''
''');

  return (double.parse(datas[0]["dette"].toString()) -
      double.parse(regle[0]["regle"].toString())); */
      return 0;
}

Future<double> soldeCaisse2() async {
  /* final db = await DatabaseHelper.instance.database;
  var ventes = await db.rawQuery('''
  SELECT SUM(regle.montant) AS t_vente 
  FROM reglements AS regle
  WHERE regle.client_id !=''
''');
  var achats = await db.rawQuery('''
  SELECT SUM(regle.montant) AS t_achat 
  FROM reglements AS regle
  WHERE regle.fournisseur_id !=''
''');
  var depenses = await db.rawQuery('''
  SELECT SUM(deps.montant) AS t_depense 
  FROM depenses AS deps
''');

  var mvtCaisse = await db.rawQuery('''
  SELECT SUM(regle.montant) AS t_mvt
  FROM reglements AS regle
  WHERE regle.fournisseur_id IS NULL AND regle.client_id IS NULL
''');
  var vent = ventes.first['t_vente'] ?? "0";
  var achat = achats.first['t_achat'] ?? "0";
  var mvtc = mvtCaisse.first['t_mvt'] ?? "0";
  var deps = depenses.first['t_depense'] ?? "0";
  return double.parse(vent.toString()) -
      double.parse(achat.toString()) +
      double.parse(mvtc.toString()) -
      double.parse(deps.toString()); */
      return 0;
}

//vente for user
Future<List<Map<String, dynamic>>> saleUserToday() async {
 /*  final db = await DatabaseHelper.instance.database;
  DateTime date = DateTime.now();
  String dateToday =
      '${date.year.toString()}-${date.month > 9 ? date.month : '0${date.month}'}-${date.day > 9 ? date.day.toString() : '0${date.day}'}';

  var datas = await db.rawQuery("""
    SELECT 
        SUM(DISTINCT d.montant_net) AS sale,
        COUNT(DISTINCT d.id) AS nb_ticket,
        SUM(ld.qte) AS qty_sale,
        SUM(ld.montant_remise) AS t_remise
    FROM 
        documents d
    LEFT JOIN 
        ligne_documents ld ON d.id = ld.document_id
    WHERE d.type_doc=2 AND d.document_date='$dateToday' AND user_id='${await getUserId()}'
    GROUP BY  d.id
  """); */

 /*  return datas; */
 return [];
}

//get marge of documents
Future<List<Map<String, dynamic>>> margeDocument() async {
  /* final db = await DatabaseHelper.instance.database;
  DateTime date = DateTime.now();
  String dateToday =
      '${date.year.toString()}-${date.month > 9 ? date.month : '0${date.month}'}-${date.day > 9 ? date.day.toString() : '0${date.day}'}';

  var datas = await db.rawQuery("""
    SELECT 
        SUM(DISTINCT d.montant_net) AS sale,
        SUM(COALESCE((ld.prix_vente_ttc - ld.prix_achat_ttc) * ld.qte - COALESCE( ld.montant_remise,0),0)) AS profit
    FROM 
        documents d
    LEFT JOIN 
        ligne_documents ld ON d.id = ld.document_id
    WHERE d.type_doc=2 AND d.document_date='$dateToday' AND user_id='${await getUserId()}'
    GROUP BY  d.id
  """);
  return datas; */
   return [];
}

//the get of
Future<List<List<Map<String, dynamic>>>> getStatisticMonth() async {
 /*  final db = await DatabaseHelper.instance.database;
  var dataMs = await db.rawQuery("""
    SELECT lds.marge_brut FROM documents AS docs
    LEFT JOIN (
      SELECT document_id, 
      SUM((lds.prix_vente_ttc-lds.prix_achat_ttc) *lds.qte)-COALESCE(lds.montant_remise,0) AS marge_brut 
      FROM ligne_documents as lds GROUP BY lds.document_id
    ) AS lds ON lds.document_id=docs.id
    WHERE docs.type_doc=2 AND strftime('%Y-%m', docs.document_date) = strftime('%Y-%m', 'now')
""");

  var dataDps = await db.rawQuery("""
    SELECT SUM(montant) AS mtn_dps FROM depenses dps
    WHERE strftime('%Y', dps.date_depense) = strftime('%Y', 'now')
""");
  return [dataMs, dataDps]; */
   return [];
}

//graphic
Future<List<Map<String, dynamic>>> statistcGraphes(int month) async {
  /* final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery("""
  SELECT COALESCE(SUM(d.montant_net), 0) AS total_montant_net FROM documents d
  WHERE CAST(substr(d.document_date, 6, 2) AS INTEGER)=$month
  AND d.type_doc=2 AND strftime('%Y', d.document_date) = strftime('%Y', 'now')
  GROUP BY d.id
""");
  return datas; */
   return [];
}

String getNameMonth(int numberMonth) {
  String nameMonth;
  switch (numberMonth) {
    case 1:
      nameMonth = "Janvier";
      break;
    case 2:
      nameMonth = "Février";
      break;
    case 3:
      nameMonth = "Mars";
      break;
    case 4:
      nameMonth = "Avril";
      break;
    case 5:
      nameMonth = "Mai";
      break;
    case 6:
      nameMonth = "Juin";
      break;
    case 7:
      nameMonth = "Juil";
      break;
    case 8:
      nameMonth = "Août";
      break;
    case 9:
      nameMonth = "Sept";
      break;
    case 10:
      nameMonth = "Oct";
      break;
    case 11:
      nameMonth = "Nov";
      break;
    default:
      nameMonth = "Déc";
      break;
  }
  return nameMonth;
}
//

Future<DateTimeRange?> pickDateRange(BuildContext context) async {
  DateTimeRange? selectedRange;
  DateTimeRange? newRange = await showDateRangePicker(
    context: context,
    firstDate: DateTime(2020),
    lastDate: DateTime(2100),
    initialDateRange: selectedRange,
    locale: Locale('fr', 'FR'),
  );

  if (newRange != null) {
    selectedRange = newRange;
  }

  return selectedRange;
}

String getFormattedDate(DateTime date) {
  return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
}

String formatDate(String date) {
  DateTime dateTime = DateTime.parse(date);
  return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}';
}
double fortoDouble(value){
  return double.parse(value.toString());
}


//
