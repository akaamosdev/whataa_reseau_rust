import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:whataa/api/api_url.dart';
import 'package:whataa/api/helper_function.dart';
import 'package:whataa/components/ligneDoc_current.dart';
import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:uuid/uuid.dart';
import 'package:whataa/models/document.dart';

import '../models/reglement_documents.dart';
import 'constant_controller.dart';


Future<List<Map<String, dynamic>>> ventePaginate({
  int offset = 0,
  String search = "",
  int type_doc=0
}) async {
  List<Map<String, dynamic>> data = [];
  try {
    String url="$venteURL?offset=${offset.toString()}&search=$search&type_doc=${type_doc.toString()}";
    final resp = await http.get(
      Uri.parse(url
      ),
      headers: await headerCustom(),
    );
    /* print(resp.body);
    print(resp.statusCode); */
    if (resp.statusCode == 200) {
      final dataDecode = utf8.decode(resp.bodyBytes);
      data =
          (jsonDecode(dataDecode) as List)
              .map((e) => e as Map<String, dynamic>)
              .toList();
    }
    // print(resp.body);
  } catch (e) {
    print(e.toString());
  }
  return data;
}









/* 
void showAlertCustomer(BuildContext context) async {
  List<Map<String, dynamic>> documents = [];
  showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: StatefulBuilder(builder: (context, setState) {
            return Container(
              color: Colors.white,
              height: MediaQuery.of(context).size.width / 2.5,
              width: MediaQuery.of(context).size.width / 2,
              child: SingleChildScrollView(
                child: Column(children: [
                  TextFormField(
                    onChanged: (value) async {
                      var art = await documentByFournis(fournisseurId: value);
                      setState(() {
                        documents = art;
                      });
                    },
                    decoration: const InputDecoration(
                      label: Text('Rechercher......'),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  Divider(),
                  Center(
                      child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: DataTable(
                      columnSpacing: 50,
                      columns: const [
                        DataColumn(label: Text('Date ')),
                        DataColumn(label: Text('N° Facture')),
                        DataColumn(label: Text('Montant')),
                        DataColumn(label: Text('Règlé')),
                        DataColumn(label: Text('Reste')),
                      ],
                      rows: List.generate(
                          documents.length,
                          (index) => DataRow(
                                  selected: selectedInde == index,
                                  onSelectChanged: (value) {
                                    if (value != null && value) {
                                      setState(
                                        () {
                                          selectedInde = index;
                                          checkDocument(index);
                                        },
                                      );
                                    }
                                  },
                                  cells: [
                                    DataCell(Text(
                                        '${documents[index]['document_date']}')),
                                    DataCell(Text(
                                        '${documents[index]['document_num']}')),
                                    DataCell(Text(
                                        '${oCcy.format(documents[index]['montant_net'])}')),
                                    DataCell(Text(
                                        '${documents[index]['paye'] != null ? oCcy.format(documents[index]['paye']) : 0}')),
                                    DataCell(Text(
                                        '${documents[index]['reste'] != null ? oCcy.format(documents[index]['reste']) : 0}')),
                                  ])),
                    ),
                  )),
                ]),
              ),
            );
          }),
          actions: [
            TextButton(
                onPressed: () {
                  Navigator.of(context).pop(context);
                },
                child: Text('Fermer')),
            TextButton(
                onPressed: () {
                  Navigator.of(context).pop(context);
                },
                child: Text('Valider')),
          ],
        );
      });
}
 */

Future<List<Map<String, dynamic>>> documentImpayerByClient(
    String clientId) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT documents.id AS docId, documents.montant_net-COALESCE(regle_docs.montant_doc_regle,0) AS reste
  FROM documents
  INNER JOIN clients ON clients.id=documents.client_id
  LEFT JOIN (
    SELECT reglement_documents.document_id, COALESCE(SUM(reglement_documents.montant),0) 
    AS montant_doc_regle FROM reglement_documents GROUP BY reglement_documents.document_id
  ) AS regle_docs ON regle_docs.document_id=documents.id
  WHERE type_doc=2 AND  clients.id='$clientId' GROUP BY documents.id
  HAVING reste>0
''');
  return datas; */
   return [];
}

//check doc regle
Future<bool> documentSolde(String docId) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT documents.id AS docId,
  documents.montant_net-COALESCE(regle_docs.montant_doc_regle,0) AS reste
  FROM documents
  LEFT JOIN (
    SELECT document_id, COALESCE(SUM(montant),0) AS montant_doc_regle 
    FROM reglement_documents 
    GROUP BY document_id
  ) AS regle_docs ON regle_docs.document_id=documents.id

  WHERE documents.id='$docId'
''');
  return datas.first['reste'] == 0 ? true : false; */
   return false;
}

Future<Map<String, dynamic>> documentReste(String docId) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT documents.id AS docId,
  documents.montant_net-COALESCE(regle_docs.montant_doc_regle,0) AS reste
  FROM documents
  LEFT JOIN (
    SELECT document_id, COALESCE(SUM(montant),0) AS montant_doc_regle 
    FROM reglement_documents 
    GROUP BY document_id
  ) AS regle_docs ON regle_docs.document_id=documents.id

  WHERE documents.id='$docId' 
''');
  return datas.first; */
  return {};
}

//
Future<List<Map<String, dynamic>>> getVersementNoUser(String clientId) async {
  /* final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT reglements.id AS reg_id,reglements.montant-COALESCE(t_regle_docs.t_montant_reg_doc,0) AS montant_reste 
FROM reglements
LEFT JOIN (
  SELECT reglement_id, SUM(reglement_documents.montant) AS t_montant_reg_doc 
  FROM reglement_documents GROUP BY reglement_id
) AS t_regle_docs ON t_regle_docs.reglement_id=reglements.id

WHERE reglements.client_id='$clientId'
AND COALESCE(t_regle_docs.t_montant_reg_doc,0)<reglements.montant
''');
  return datas; */
   return [];
}

//
Future<List<Map<String, dynamic>>> getVersementNoFournisseur(
    String fournisseurId) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT reglements.id AS reg_id,reglements.montant-COALESCE(t_regle_docs.t_montant_reg_doc,0) AS
montant_reste FROM reglements
LEFT JOIN (
  SELECT reglement_id, SUM(reglement_documents.montant) AS t_montant_reg_doc 
  FROM reglement_documents GROUP BY reglement_id
) AS t_regle_docs ON t_regle_docs.reglement_id=reglements.id

WHERE reglements.fournisseur_id='$fournisseurId'
AND COALESCE(t_regle_docs.t_montant_reg_doc,0)<reglements.montant
''');
  return datas; */
   return [];
}

//reglement automatique
Future<void> regleWithVersement(
    clientId, docId, restePaye, montantDispo, regleId) async {
  double montant = 0;
  if (restePaye <= montantDispo) {
    montant = restePaye;
  } else {
    montant = montantDispo;
  }
  if (montant != 0) {
    var regleDoc = ReglementDocument(
      id: const Uuid().v4(),
      reglement_id: regleId,
      document_id: docId,
      synchronise: 0,
      montant: montant,
    );
    await constantInsert(regleDoc, 'reglement_documents');
  }
}

//adjust with payment by id
Future<void> regleWithVersementById(
    regleId, docId, montantReglement, restePaye) async {
  double montant = 0;
  if (restePaye <= montantReglement) {
    montant = restePaye;
  } else {
    montant = montantReglement;
  }
  if (montant != 0) {
    var regleDoc = ReglementDocument(
      id: const Uuid().v4(),
      reglement_id: regleId,
      document_id: docId,
      synchronise: 0,
      montant: montant,
    );
    await constantInsert(regleDoc, 'reglement_documents');
  }
}

//
Future<double> getVersementNoUserById(String regleId) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
SELECT reglements.montant-COALESCE(t_regle_docs.t_montant_reg_doc,0) AS montant_reste 
FROM reglements
LEFT JOIN (
  SELECT reglement_id, SUM(reglement_documents.montant) AS t_montant_reg_doc 
  FROM reglement_documents GROUP BY reglement_id
) AS t_regle_docs ON t_regle_docs.reglement_id=reglements.id

WHERE reglements.id='$regleId'
''');
  return double.parse(datas.first['montant_reste'].toString()); */
  return 0;
}

//////////Fournisseur
Future<List<Map<String, dynamic>>> documentImpayerByFournisseur(
    String clientId) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT documents.id AS docId, documents.montant_net-COALESCE(regle_docs.montant_doc_regle,0) AS reste
  FROM documents
  INNER JOIN fournisseurs ON fournisseurs.id=documents.fournisseur_id
  LEFT JOIN (
    SELECT reglement_documents.document_id, COALESCE(SUM(reglement_documents.montant),0) 
    AS montant_doc_regle FROM reglement_documents GROUP BY reglement_documents.document_id
  ) AS regle_docs ON regle_docs.document_id=documents.id
  WHERE type_doc=1 AND  fournisseurs.id='$clientId' GROUP BY documents.id
  HAVING reste>0
''');
  return datas; */
   return [];
}

// data ticket
Future<List<dynamic>>getDataTicket(String docId) async{
/* final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(''' 
  SELECT cls.denomination,document_num,montant_ttc,montant_remise,montant_net,montant_client,
  montant_client-montant_net AS monnaie, usr.name FROM documents docs
  INNER JOIN clients cls ON cls.id=docs.client_id
  INNER JOIN users usr ON usr.id=docs.user_id
  WHERE docs.id=?
  GROUP BY docs.id
  ''',[docId]);
  
  var lignes = await db.rawQuery(''' 
  SELECT prix_vente_ttc, qte, montant_remise, montant_net, name FROM ligne_documents lgs
  INNER JOIN articles arts ON arts.id=lgs.article_id
  WHERE document_id=?
  GROUP BY lgs.id
  ''',[docId]);
  return [datas.first,lignes]; */
   return [];

}

