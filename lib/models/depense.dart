import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:intl/intl.dart';

class Depense {
  String? id;
  String? code;
  String? date_depense;
  String? comment;
  String? type_depense_id;
  int? user_id;
  String? caisse_id;
  String? montant;
  String? mode_paiement_id;
  String? ref_piece;
  int? synchronise;

  Depense({
    required this.id,
    required this.code,
    required this.date_depense,
    this.comment,
    required this.type_depense_id,
    required this.user_id,
    required this.caisse_id,
    required this.montant,
    required this.mode_paiement_id,
    this.ref_piece,
   required this.synchronise,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "code": code,
      "date_depense": date_depense,
      "comment": comment,
      "type_depense_id": type_depense_id,
      "user_id": user_id,
      "caisse_id": caisse_id,
      "montant": montant,
      "mode_paiement_id": mode_paiement_id,
      "ref_piece": ref_piece,
      'created_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
      "synchronise": synchronise,
    };
  }
}

Future<List<Map<String, dynamic>>> depenseAll(int offset) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT depenses.*, caisses.name AS caisse, type_depenses.name AS type, mode_paiements.name AS mode
  FROM depenses
  INNER JOIN type_depenses ON type_depenses.id=depenses.type_depense_id
  INNER JOIN caisses ON caisses.id=depenses.caisse_id
  INNER JOIN mode_paiements ON mode_paiements.id=depenses.mode_paiement_id
  ORDER BY depenses.date_depense DESC
  LIMIT 25 OFFSET $offset
   ''');
  return datas; */
    return [];
}

//format data
Depense depenseFormat(Map<String, dynamic> depense) {
  return Depense(
    id: depense['id'],
    date_depense: depense['date_depense'],
    code: depense['code'],
    comment: depense['comment'],
    user_id: depense['user_id'],
    caisse_id: depense['caisse_id'],
    montant: depense['montant'],
    type_depense_id: depense['type_depense_id'],
    mode_paiement_id: depense['mode_paiement_id'],
    synchronise:0,
  );
}
