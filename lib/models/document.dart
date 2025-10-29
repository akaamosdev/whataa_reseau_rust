import 'dart:convert';

import 'package:whataa/components/ligneDoc_current.dart';
import 'package:whataa/controllers/constant_controller.dart';
import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class Document {
  String? id;
  String? user_id;
  String? document_num;
  String? fournisseur_id;
  String? doc_fils_id;
  String? doc_parent_id;
  String client_id;
  String document_date;
  String? depot_id;
  String? commentaire;
  int? type_doc;
  double? nombre_article;
  double? montant_ttc;
  double? montant_net;
  double? taux_remise;
  double? montant_remise;
  double? montant_tva;
  double? montant_airsi;
  double? montant_client;
  String? boutique_id;
  int? attente;
  int? regler;
  int? synchronise;
  String? client;
  bool? is_edit;

  Document(
      {this.id,
      required this.user_id,
      this.document_num,
      required this.fournisseur_id,
      this.doc_fils_id,
      this.doc_parent_id,
      required this.client_id,
      required this.document_date,
      required this.depot_id,
      this.commentaire,
      this.type_doc,
      this.nombre_article,
      this.montant_ttc,
      this.montant_net,
      this.taux_remise,
      this.montant_remise,
      this.montant_client,
      this.montant_tva,
      this.montant_airsi,
      required this.boutique_id,
      this.attente,
      this.regler,
      this.synchronise,
      this.client,
      this.is_edit
      });
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      "id": id,
      "user_id": user_id,
      "document_num": document_num,
      "fournisseur_id": fournisseur_id,
      "doc_fils_id": doc_fils_id??"",
      "doc_parent_id": doc_parent_id??"",
      "client_id": client_id,
      "document_date": document_date,
      "depot_id": depot_id,
      "commentaire": commentaire??"",
      "type_doc": type_doc,
      "nombre_article": nombre_article,
      "montant_ttc": montant_ttc,
      "montant_net": montant_net,
      "taux_remise": taux_remise ?? 0,
      "montant_remise": montant_remise?? 0,
      "montant_tva": montant_tva ?? 0,
      "montant_airsi": montant_airsi ?? 0,
      "montant_client": montant_client ?? 0,
      "boutique_id": boutique_id,
      "attente": attente ?? 0,
      "synchronise": synchronise,
      "regler": regler ?? 0,
      "is_edit": is_edit ?? false,
      "created_at": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())
    };
  }

  //convert to json
 /*  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['document']['id'],
      document_num: json['document']['document_num'],
      fournisseur_id: json['document']['fournisseur_id'],
      client_id: json['document']['client_id'],
      document_date: json['document']['document_date'],
      depot_id: json['document']['depot_id'],
      commentaire: json['document']['commentaire'],
      type_doc: json['document']['type_doc'],
      nombre_article: json['document']['nombre_article'],
      montant_ttc: json['document']['montant_ttc'],
      montant_net: json['document']['montant_net'],
      taux_remise: json['document']['taux_remise'],
      montant_remise: json['document']['montant_remise'],
      montant_tva: json['document']['montant_tva'],
      montant_airsi: json['document']['montant_airsi'],
      montant_client: json['document']['montant_client'],
      boutique_id: json['document']['boutique_id'],
      attente: json['document']['attente'],
      regler: json['document']['regler'],
      client: json['document']['client'],
    );
  } */
}

//
Future<Map<String, dynamic>> documentById({required String documentId}) async {
  /* final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT documents.*,fournisseurs.*,SUM(ligne_documents.montant_net) AS mont_ht,
   documents.montant_net-COALESCE(SUM(reglements.montant),0) AS reste
  FROM documents INNER JOIN fournisseurs ON fournisseurs.id=documents.fournisseur_id
  LEFT JOIN ligne_documents ON ligne_documents.document_id=documents.id
  LEFT JOIN reglements ON reglements.document_id=documents.id
  WHERE documents.id='$documentId' GROUP BY documents.id
''');
  return datas[0]; */
   return {};
}

//client
Future<Map<String, dynamic>> documentByClientId(
    {required String documentId}) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT documents.*,clients.*,SUM(ligne_documents.montant_net) AS mont_ht,SUM(DISTINCT reglements.montant) AS regle,
  documents.montant_net-COALESCE(SUM(DISTINCT reglements.montant),0) AS reste FROM documents
  INNER JOIN clients ON clients.id=documents.client_id
  LEFT JOIN ligne_documents ON ligne_documents.document_id=documents.id
  LEFT JOIN reglements ON reglements.document_id=documents.id
  WHERE documents.id='$documentId' GROUP BY documents.id
''');
  return datas[0]; */
   return {};
}

//document isDelete
Future<bool> documentIsDelete({required String documentId}) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT documents.*, reglements.id As regleId FROM documents 
  LEFT JOIN reglements ON reglements.document_id=documents.id
  WHERE documents.id='$documentId' GROUP BY documents.id
''');
  if (datas[0]["regleId"] == null) {
    if (datas[0]["id"] != null) {
      documentDeleteFils(datas[0]["id"].toString());
    }
    documentDelete(documentId);
    return true;
  } */
  return false;
}

Future<List<Map<String, dynamic>>> articleRuptures() async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT articles.*,COALESCE(SUM(lignes.qte_mvt_stock),0) AS stock FROM articles 
  LEFT JOIN ligne_documents lignes ON lignes.article_id=articles.id
  WHERE is_stock=1
  GROUP BY articles.id
  HAVING stock <=5
''');
  return datas; */
   return [];
}
//facture by provider
Future<List<Map<String, dynamic>>> documentByFournis(
    {required String fournisseurId}) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT documents.*,SUM(reglements.montant) AS paye, documents.montant_net-COALESCE(SUM(reglements.montant),0) AS reste
  FROM documents 
  LEFT JOIN reglements ON reglements.document_id=documents.id
  WHERE documents.fournisseur_id='$fournisseurId' AND documents.type_doc=1
  GROUP BY documents.id
  HAVING reste>0
''');
  return datas; */
   return [];
}

Future<List<LigneDocCu>> ligneDocumentById({required String documentId}) async {
/*   final db = await DatabaseHelper.instance.database;
  var maps = await db.rawQuery('''
  SELECT ligne_documents.*, articles.name AS article, articles.is_stock AS is_stock,
  articles.code_bar AS codebar, unites.name AS unite
  FROM ligne_documents
  INNER JOIN articles ON articles.id=ligne_documents.article_id
  INNER JOIN unites ON unites.id=articles.unite_id
  WHERE document_id='$documentId'
''');
  return List.generate(maps.length, (index) {
    return LigneDocCu(
        articleId: maps[index]['article_id'].toString(),
        article: maps[index]['article'].toString(),
        codeBar: maps[index]['codebar'].toString(),
        code: maps[index]['code'].toString(),
        unite: maps[index]['unite'].toString(),
        qty: double.tryParse(maps[index]['qte'].toString()),
        tauxRemise: double.tryParse(maps[index]['taux_remise'].toString()),
        montantRemise:
            double.tryParse(maps[index]['montant_remise'].toString()),
        priceBuy: double.tryParse(maps[index]['prix_achat_ttc'].toString()),
        priceSeller: double.tryParse(maps[index]['prix_vente_ttc'].toString()),
        total: double.tryParse(maps[index]['montant_net'].toString()),
        isStock: int.parse(maps[index]['is_stock'].toString()));
  }); */
   return [];
}

///insert
Future<int> documentInsert(Document document) async {
/*   final db = await DatabaseHelper.instance.database;
  return db.insert(
    "documents",
    document.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

///update
Future<int> documentUpdate(Document document) async {
/*   final db = await DatabaseHelper.instance.database;
  return db.update(
    "documents",
    document.toMap(),
    where: "id=?",
    whereArgs: [document.id],
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

///update
Future<int> documentParent(String documentParentId, String docFilsId) async {
/*   final db = await DatabaseHelper.instance.database;
  return db.update(
    "documents",
    {"doc_fils_id": docFilsId},
    where: "id=?",
    whereArgs: [documentParentId],
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

///update
Future<int> documentDeleteFils(String docFilsId) async {
/*   final db = await DatabaseHelper.instance.database;
  return db.update(
    "documents",
    {"doc_fils_id": null},
    where: "doc_fils_id=?",
    whereArgs: [docFilsId],
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

//
///confirm invoice
Future<int> documentConfirme(String docFilsId) async {
/*   final db = await DatabaseHelper.instance.database;
  return db.update(
    "documents",
    {"doc_fils_id": docFilsId},
    where: "id=?",
    whereArgs: [docFilsId],
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

//reset ligne_document
Future<List<Map<String, dynamic>>> resetLigneDocuments(
    {required String documentId}) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
DELETE FROM ligne_documents  WHERE ligne_documents.document_id='$documentId'
''');
  return datas; */
  return [];
  
}

//delete document
///update
Future<int> documentDelete(String documentId) async {
/*   final db = await DatabaseHelper.instance.database;
  db.delete(
    "ligne_documents",
    where: "document_id=?",
    whereArgs: [documentId],
  );
  return db.delete(
    "documents",
    where: "id=?",
    whereArgs: [documentId],
  ); */
    return 0;
}

Future<void> confirmeDelete(
    BuildContext context, String id, Function loadData) async {
  return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Alert"),
          content: const Text("Voulez vous supprimer cet élément"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, 'Fermer');
              },
              child: const Text('Fermer'),
            ),
            TextButton(
              onPressed: () async {
                bool sta = await documentIsDelete(documentId: id);
                if (!sta) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(
                          "Désolé ce document ne peut pas être supprimer ")));
                }
                loadData();
                Navigator.pop(context, 'Ok');
              },
              child: const Text('Ok'),
            ),
          ],
        );
      });
}

class DetailDocument {
  String fournisseur;
  String document_num;
  String document_date;
  double mont_ht;
  double montant_remise;
  double montant_airsi;
  double montant_tva;
  double montant_net;
  double? paye;
  double? reste;
  List<LigneDocCu> lignes;

  DetailDocument(
      {required this.fournisseur,
      required this.document_num,
      required this.document_date,
      required this.mont_ht,
      required this.montant_remise,
      required this.montant_airsi,
      required this.montant_tva,
      required this.montant_net,
      this.paye,
      this.reste,
      required this.lignes});
}

//type de document
/**
 * Achat=== 1=facture, 12=bc, 13=bl, 14=retour fournisseur
 * Vente=== 2=Vente,
 * 
 */