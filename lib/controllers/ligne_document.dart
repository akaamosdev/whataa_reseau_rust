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

Future<void> saveDocumentWithLignes(Document document, List<LigneDocument> lignes) async {
 /*  final db = await DatabaseHelper.instance.database;

  await db.transaction((txn) async {
    // Insérer le document
    await txn.insert(
      "documents",
      document.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Créer un batch pour les lignes
    final batch = txn.batch();
    for (var ligne in lignes) {
      batch.insert(
        "ligne_documents",
        ligne.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    // Exécuter le batch
    await batch.commit(noResult: true);
  }); */
}
