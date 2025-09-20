import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:intl/intl.dart';

class Client {
  String? id;
  String? code;
  String? denomination;
  String? nb_commerce;
  String? nb_contribuable;
  String? address_phy;
  String? boite_postale;
  String? phone_fix;
  String? phone_mobil_1;
  int? defaut;
  String? faxe;
  String? address_mail;
  String? boutique_id;
  int? synchronise;

  Client(
      {required this.id,
      this.code,
      required this.denomination,
      this.nb_commerce,
      this.nb_contribuable,
      this.address_phy,
      this.boite_postale,
      this.phone_fix,
      this.phone_mobil_1,
      this.defaut,
      this.faxe,
      required this.address_mail,
      required this.boutique_id,
      required this.synchronise});

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "denomination": denomination,
      "code": code,
      "nb_commerce": nb_commerce,
      "nb_contribuable": nb_contribuable,
      "address_phy": address_phy,
      "boite_postale": boite_postale,
      "phone_fix": phone_fix,
      "phone_mobil": phone_mobil_1,
      "defaut": defaut,
      "faxe": faxe,
      "address_mail": address_mail,
      "boutique_id": boutique_id,
      "synchronise": synchronise,
      "created_at": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())
    };
  }
}

Future<List<Map<String, dynamic>>> clientSearch(String search) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
    SELECT * FROM clients WHERE code LIKE '%$search%' OR ( denomination LIKE '%$search%' OR phone_mobil LIKE '%$search%')
    ''');
  return datas; */
    return [];
}

Future<List<Map<String, dynamic>>> clientPaginate(
    int offset, String search) async {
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
    return [];
}
