import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:intl/intl.dart';

class ReglementDocument {
  String? id;
  String? reglement_id;
  String? document_id;
  double? montant;
  int? synchronise;

  ReglementDocument(
      {required this.id,
      required this.reglement_id,
      required this.document_id,
      required this.montant,
     required this.synchronise});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reglement_id': reglement_id,
      'document_id': document_id,
      'montant': montant,
      'created_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
      "synchronise": synchronise
    };
  }
}

//delete regledoc by regle
Future<int> regleDocDelete(String regleId) async {
/*   final db = await DatabaseHelper.instance.database;
  return db.delete(
    'reglement_documents',
    where: 'reglement_id=?',
    whereArgs: [regleId],
  ); */
  return 0;
}
