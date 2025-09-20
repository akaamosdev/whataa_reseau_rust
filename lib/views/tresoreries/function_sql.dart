import 'package:whataa/data_helpers/dbase_second.dart';

Future<List<Map<String, dynamic>>> cumulCA(
  String startDate,
  String endDate,
) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(
    """
  SELECT date_mvt ,COALESCE(SUM(achat),0) AS s_achat, COALESCE(SUM(vente),0) AS s_vente,
   COALESCE(SUM(depense),0) AS s_depense, 
   COALESCE(SUM(vente),0)-COALESCE(SUM(achat),0)-COALESCE(SUM(depense),0) AS marge
  FROM (
    SELECT document_date AS date_mvt, montant_net AS achat, 0 AS vente, 0 AS depense FROM documents
    WHERE type_doc=1

    UNION ALL

    SELECT document_date AS date_mvt, 0 AS achat, montant_net AS vente, 0 AS depense FROM documents
    WHERE type_doc=2

    UNION ALL

    SELECT date_depense AS date_mvt,0 AS achat, 0 AS vente, montant AS depense FROM depenses
    

  ) AS mvts_ca WHERE date_mvt BETWEEN ? AND ? 
  GROUP BY date_mvt
""",
    [startDate, endDate],
  );
  return datas; */
   return [];
}
//mvt caisse
Future<List<Map<String, dynamic>>> mvtCaisses(
  String startDate,
  String endDate,
  String caisseId
)async{
/*     final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery("""
      SELECT date_mvt, label, debit, credit,
       SUM(credit - debit) OVER (ORDER BY date_mvt, sort_order) AS solde_pro
    FROM (
      SELECT caisse_id, reglement_date AS date_mvt,
            'Paiement fournisseur' AS label,
            montant AS debit, 0 AS credit,
            2 AS sort_order
      FROM reglements
      WHERE fournisseur_id IS NOT NULL AND fournisseur_id != ''

      UNION ALL

      SELECT caisse_id, reglement_date AS date_mvt,
            'Paiement client' AS label,
            0 AS debit, montant AS credit,
            1 AS sort_order
      FROM reglements
      WHERE client_id IS NOT NULL AND client_id != ''

      UNION ALL

      SELECT caisse_id, date_depense AS date_mvt,
            'Dépense' AS label,
            montant AS debit, 0 AS credit,
            3 AS sort_order
      FROM depenses
  ) AS mvts
  WHERE caisse_id = ?
    AND date_mvt BETWEEN ? AND ?
  ORDER BY date_mvt ASC, sort_order ASC

""",[caisseId,startDate,endDate]);
return datas; */
 return [];
}

Future<List<Map<String,dynamic>>> mvtDepenses(
  String startDate,String endDate
)async{
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery("""
    SELECT deps.*,caisses.name AS cais,type_depenses.name AS type FROM depenses deps
    INNER JOIN caisses ON deps.caisse_id=caisses.id
    INNER JOIN type_depenses ON deps.type_depense_id=type_depenses.id
    WHERE deps.date_depense BETWEEN ? AND ?
""",[startDate,endDate]);
return datas; */
 return [];
}