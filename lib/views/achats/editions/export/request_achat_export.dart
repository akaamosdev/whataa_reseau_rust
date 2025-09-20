
import 'package:whataa/data_helpers/dbase_second.dart';

Future<List<Map<String, dynamic>>> cumulBuyByProductPeriode(
  String startDate,
  String endDate,
) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(
    """
    SELECT code_bar,name, SUM(sum_achat) AS achat,  SUM(sum_remise) AS sum_remise, 
    SUM(sum_qte) AS sum_qte
    FROM articles
    INNER JOIN (
      SELECT 
      SUM(lignes.prix_achat_ttc*lignes.qte-lignes.montant_remise) AS sum_achat,
      SUM(lignes.montant_remise) AS sum_remise,
      SUM(lignes.qte) AS sum_qte, article_id FROM
      ligne_documents lignes
      INNER JOIN documents ON documents.id=lignes.document_id
      WHERE type_doc=1 AND document_date BETWEEN ? AND ?
      GROUP BY article_id
    ) AS lignes ON lignes.article_id=articles.id
     GROUP BY articles.id ORDER BY sum_qte DESC
    
""",
    [startDate, endDate],
  );
  return datas; */
   return [];
}
//
Future<List<Map<String, dynamic>>> cumulAchatFacturePeriode(
  String startDate,
  String endDate,
  String fournisseurId,
) async {
  var compa=fournisseurId.isNotEmpty?'=':'!=';
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(
    """
   SELECT document_num, docs.montant_net,
    document_date, montant_remise,
    fournisseurs.denomination AS fournisseur
    FROM documents docs
    INNER JOIN fournisseurs ON fournisseurs.id=docs.fournisseur_id
    WHERE type_doc=? AND fournisseur_id $compa ? AND document_date BETWEEN ? AND ?
    GROUP BY docs.id
""",
    [1,fournisseurId,startDate, endDate],
  );
  return datas; */
   return [];
}
//
Future<List<Map<String, dynamic>>> reglementFournisseurCumul(
  String fournisseurId,
  String dateStart,
  String dateEnd,
) async {
  /* final db = await DatabaseHelper.instance.database;

  String whereClause = '';
  List<dynamic> params = [];

  if (fournisseurId.isNotEmpty) {
    whereClause += 'reglements.fournisseur_id = ? AND ';
    params.add(fournisseurId);
  }

  whereClause += 'reglement_date BETWEEN ? AND ?';
  params.addAll([dateStart, dateEnd]);

  var datas = await db.rawQuery('''
    SELECT reglement_num, reglement_date, montant,
           fournisseurs.denomination AS fournisseur, 
           caisses.name AS caisse, 
           mode_paiements.name AS modePay
    FROM reglements 
    INNER JOIN fournisseurs ON fournisseurs.id = reglements.fournisseur_id
    INNER JOIN caisses ON reglements.caisse_id = caisses.id
    INNER JOIN mode_paiements ON reglements.mode_paiement_id = mode_paiements.id
    WHERE $whereClause
    GROUP BY reglements.id 
    ORDER BY reglements.reglement_num DESC
  ''', params);

  return datas; */
   return [];
}
//
Future<List<Map<String, dynamic>>> detteFournisseur(
) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery("""
  SELECT 
    fournisseurs.denomination, 
    fournisseurs.phone_mobil, 
    COALESCE(fournisseurs.s_achat, 0) AS s_achat, 
    COALESCE(retours.s_retour, 0) AS s_retour, 
    COALESCE(regles.t_pay, 0) AS t_pay, 
    (COALESCE(fournisseurs.s_achat, 0) - COALESCE(retours.s_retour, 0) - COALESCE(regles.t_pay, 0)) AS solde
    FROM fournisseurs
    LEFT JOIN (
        SELECT COALESCE(SUM(montant_net), 0) AS s_achat, fournisseur_id 
        FROM documents 
        WHERE type_doc = 1 
        GROUP BY fournisseur_id
    ) AS fournisseurs ON fournisseurs.fournisseur_id = fournisseurs.id
    LEFT JOIN (
        SELECT COALESCE(SUM(montant_net), 0) AS s_retour, fournisseur_id 
        FROM documents 
        WHERE type_doc = 13 
        GROUP BY fournisseur_id
    ) AS retours ON retours.fournisseur_id = fournisseurs.id
    LEFT JOIN (
        SELECT COALESCE(SUM(montant), 0) AS t_pay, fournisseur_id 
        FROM reglements 
        GROUP BY fournisseur_id
    ) AS regles ON regles.fournisseur_id = fournisseurs.id
    GROUP BY fournisseurs.id
    HAVING solde>0


    """);
  return datas; */
   return [];
}