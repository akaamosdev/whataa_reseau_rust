import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:intl/intl.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class Reglement {
  String? id;
  String? user_id;
  String? client_id;
  String? fournisseur_id;
  String? document_id;
  String? boutique_id;
  String? caisse_id;
  String? reglement_num;
  String? reglement_date;
  String? commentaire;
  String? reference;
  double? montant;
  String? mode_paiement_id;
  int? synchronise;

  Reglement({
    required this.id,
    required this.user_id,
    this.client_id,
    this.fournisseur_id,
    required this.document_id,
    required this.boutique_id,
    required this.caisse_id,
    required this.reglement_num,
    required this.reglement_date,
    this.commentaire,
    required this.montant,
    required this.mode_paiement_id,
    this.reference,
    required this.synchronise,
  });
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "user_id": user_id,
      "client_id": client_id,
      "fournisseur_id": fournisseur_id,
      "document_id": document_id,
      "boutique_id": boutique_id,
      "caisse_id": caisse_id,
      "reglement_num": reglement_num,
      "reglement_date": reglement_date,
      "montant": montant,
      "mode_paiement_id": mode_paiement_id,
      "commentaire": commentaire,
      "reference": reference,
      "created_at": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
      "synchronise": synchronise,
    };
  }

  //convert to json
  factory Reglement.fromJson(Map<String, dynamic> json) {
    return Reglement(
      id: json['article']['id'],
      user_id: json['article']['user_id'],
      client_id: json['article']['client_id'],
      document_id: json['article']['document_id'],
      boutique_id: json['article']['boutique_id'],
      caisse_id: json['article']['caisse_id'],
      reglement_num: json['article']['reglement_num'],
      reglement_date: json['article']['reglement_date'],
      commentaire: json['article']['commentaire'],
      montant: json['article']['montant_nr'],
      mode_paiement_id: json['article']['mode_paiement_id'],
      synchronise: 0,
    );
  }
}

/////request
Future<int> reglementInsert(Reglement reglement) async {
/*   final db = await DatabaseHelper.instance.database;

  return db.insert(
    "reglements",
    reglement.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

//
Future<int> reglementUpdate(Reglement reglement) async {
/*   final db = await DatabaseHelper.instance.database;
  return db.update(
    "reglements",
    where: 'id=?',
    whereArgs: [reglement.id],
    reglement.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
   return 0;
}

// fournisseur
Future<List<Map<String, dynamic>>> reglementFournisseurAll(int offset) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
  SELECT reglements.*,fournisseurs.denomination AS fournisseur, 
  caisses.name AS caisse, documents.document_num AS document_num,
  mode_paiements.name AS modePay
  FROM reglements 
  INNER JOIN documents ON documents.id=reglements.document_id
  INNER JOIN fournisseurs ON fournisseurs.id=reglements.fournisseur_id
  INNER JOIN caisses ON reglements.caisse_id=caisses.id
  INNER JOIN mode_paiements ON reglements.mode_paiement_id=mode_paiements.id
  WHERE reglements.fournisseur_id != ''
  GROUP BY reglements.id 
  ORDER BY reglements.reglement_num DESC
  LIMIT 25 OFFSET $offset
''');
  return datas; */
   return [];
}

//
Future<List<Map<String, dynamic>>> reglementFournisseurSearch(
  String search,
) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
  SELECT reglements.*,fournisseurs.denomination AS fourni, caisses.name AS caisse, documents.document_num AS document_num,
  mode_paiements.name AS modePay
  FROM reglements 
  LEFT JOIN documents ON documents.id=reglements.document_id
  INNER JOIN fournisseurs ON fournisseurs.id=reglements.fournisseur_id
  INNER JOIN caisses ON reglements.caisse_id=caisses.id
  INNER JOIN mode_paiements ON reglements.mode_paiement_id=mode_paiements.id
  WHERE reglements.fournisseur_id != '' AND 
  (fournisseurs.denomination LIKE '%$search%' OR reglements.reglement_num LIKE '%$search%'
   OR reglements.montant LIKE '%$search%' OR reglements.reglement_date LIKE '%$search%')
  GROUP BY reglements.id 
  ORDER BY reglements.reglement_num DESC
  LIMIT 25
''');
  return datas; */
   return [];
}

//
Future<List<Map<String, dynamic>>> reglementClientSearch(String search) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
  SELECT reglements.*,clients.denomination AS client, caisses.name AS caisse, documents.document_num AS document_num,
  mode_paiements.name AS modePay
  FROM reglements 
  LEFT JOIN documents ON documents.id=reglements.document_id
  INNER JOIN clients ON clients.id=reglements.client_id
  INNER JOIN caisses ON reglements.caisse_id=caisses.id
  INNER JOIN mode_paiements ON reglements.mode_paiement_id=mode_paiements.id
  WHERE reglements.client_id != '' AND 
  (clients.denomination LIKE '%$search%' OR reglements.reglement_num LIKE '%$search%'
   OR reglements.montant LIKE '%$search%' OR reglements.reglement_date LIKE '%$search%')
  GROUP BY reglements.id 
  ORDER BY reglements.reglement_num DESC
  LIMIT 25
''');
  return datas; */
   return [];
}

//client
Future<List<Map<String, dynamic>>> reglementClientll(int offset) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
  SELECT reglements.*,clients.denomination AS client, caisses.name AS caisse, documents.document_num AS document_num,
  mode_paiements.name AS modePay
  FROM reglements 
  INNER JOIN documents ON documents.id=reglements.document_id
  INNER JOIN clients ON clients.id=reglements.client_id
  INNER JOIN caisses ON reglements.caisse_id=caisses.id
  INNER JOIN mode_paiements ON reglements.mode_paiement_id=mode_paiements.id
  WHERE reglements.client_id != ''
  GROUP BY reglements.id 
  ORDER BY reglements.reglement_num DESC
  LIMIT 25 OFFSET $offset
''');
  return datas; */
   return [];
}

//
//regleEdition
Future<List<Map<String, dynamic>>> reglementFournisseurEdition(String fournisseurId) async {
/*   final db = await DatabaseHelper.instance.database;
  String comparator = fournisseurId != "" ? "=" : "!=";
  var datas = db.rawQuery(
    '''
  SELECT reglements.*,fournisseurs.denomination AS fournisseur, caisses.name AS caisse, documents.document_num AS document_num,
  mode_paiements.name AS modePay
  FROM reglements 
  INNER JOIN documents ON documents.id=reglements.document_id
  INNER JOIN fournisseurs ON fournisseurs.id=reglements.fournisseur_id
  INNER JOIN caisses ON reglements.caisse_id=caisses.id
  INNER JOIN mode_paiements ON reglements.mode_paiement_id=mode_paiements.id
  WHERE reglements.fournisseur_id $comparator ?
  GROUP BY reglements.id 
  ORDER BY reglements.reglement_num DESC
''',
    [fournisseurId],
  );
  return datas; */
   return [];
}

//
Future<List<Map<String, dynamic>>> reglementClientEdition(
  String clientId,
  String dateStart,
  String dateEnd,
) async {
 /*  final db = await DatabaseHelper.instance.database;
  String whereClause = '';
  List<dynamic> params = [];

  if (clientId.isNotEmpty) {
    whereClause += 'reglements.client_id = ? AND ';
    params.add(clientId);
  }

  whereClause += 'reglement_date BETWEEN ? AND ?';
  params.addAll([dateStart, dateEnd]);

  var datas = await db.rawQuery('''
    SELECT reglement_num, reglement_date, montant,
           clients.denomination AS client, 
           caisses.name AS caisse, 
           mode_paiements.name AS modePay
    FROM reglements 
    INNER JOIN clients ON clients.id = reglements.client_id
    INNER JOIN caisses ON reglements.caisse_id = caisses.id
    INNER JOIN mode_paiements ON reglements.mode_paiement_id = mode_paiements.id
    WHERE $whereClause
    GROUP BY reglements.id 
    ORDER BY reglements.reglement_num DESC
  ''', params);

  return datas; */
   return [];
}

//delete reglement
Future<int> regleDelete(String id) async {
 /*  final db = await DatabaseHelper.instance.database;
  return db.delete("reglements", where: 'id=?', whereArgs: [id]); */
  return 0;
}
