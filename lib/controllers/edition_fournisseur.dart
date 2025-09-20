import 'package:whataa/components/ligneDoc_current.dart';
import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:whataa/models/document.dart';

Future<List<DetailDocument>> documentFournisseurByType(
    {required int typeDoc,
    required String startDate,
    required String endDate,
    required String fournisseurId}) async {
/*   final db = await DatabaseHelper.instance.database;
  String comparator = fournisseurId != "" ? "=" : "!=";
  var datas = await db.rawQuery('''
  SELECT documents.*,documents.id AS document_id,fournisseurs.denomination,SUM(ligne_documents.montant_net) AS mont_ht, 
  documents.montant_net-COALESCE(SUM(reglements.montant),0) AS reste
  FROM documents INNER JOIN fournisseurs ON fournisseurs.id=documents.fournisseur_id
  LEFT JOIN ligne_documents ON ligne_documents.document_id=documents.id
  LEFT JOIN reglements ON reglements.document_id=documents.id
  WHERE  fournisseurs.id $comparator ? AND documents.type_doc=? AND documents.document_date BETWEEN ? AND ? GROUP BY documents.id
''', [fournisseurId, typeDoc, startDate, endDate]);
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

//
Future<List<DetailDocument>> documentFournisseurImpayer(
    {required String startDate,
    required String endDate,
    required String fournisseurId}) async {
  /* final db = await DatabaseHelper.instance.database;
  String comparator = fournisseurId != "" ? "=" : "!=";
  var datas = await db.rawQuery('''
  SELECT documents.*,documents.id AS document_id,fournisseurs.denomination,SUM(ligne_documents.montant_net) AS mont_ht, 
  documents.montant_net-COALESCE(SUM(reglements.montant),0.0) AS reste, COALESCE(SUM(reglements.montant),0.0) AS paye
  FROM documents INNER JOIN fournisseurs ON fournisseurs.id=documents.fournisseur_id
  LEFT JOIN ligne_documents ON ligne_documents.document_id=documents.id
  LEFT JOIN reglements ON reglements.document_id=documents.id
  WHERE type_doc=1 AND  fournisseurs.id $comparator ? AND documents.document_date BETWEEN ? AND ? GROUP BY documents.id
  HAVING reste>0
''', [fournisseurId, startDate, endDate]);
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
        paye: datas[index]["reste"] as double,
        reste: datas[index]["paye"] as double,
        lignes: lignesList[index]);
  }); */
   return [];
}

//
Future<List<LigneDocCu>> ligneDocumentByDocument(
    {required String documentId}) async {
  /* final db = await DatabaseHelper.instance.database;
  /*  String placeholders = List.filled(documentId.length, '?').join(','); */
//String documentIdsString = documentId.map((id) => "'$id'").join(',');

  var maps = await db.rawQuery('''
  SELECT ligne_documents.*, articles.name AS article, articles.code_bar AS codebar,
  articles.is_stock AS is_stock, unites.name AS unite
  FROM ligne_documents
  INNER JOIN articles ON articles.id=ligne_documents.article_id
  INNER JOIN unites ON unites.id=articles.unite_id
  WHERE ligne_documents.document_id ='$documentId'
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
        total: double.tryParse(
          maps[index]['montant_net'].toString(),
        ),
        isStock: int.parse(maps[index]['is_stock'].toString()));
  }); */
   return [];
}
