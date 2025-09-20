import 'package:whataa/data_helpers/dbase_second.dart';

Future<List<Map<String, dynamic>>> cumulSaleByPeriode(
  String startDate,
  String endDate,
) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(
    '''
    SELECT COALESCE(SUM(montant_net),0) AS sum_mont,document_date,
     COALESCE(SUM(sum_marge),0) AS marge, 
    SUM(sum_remise) AS remise FROM documents
    INNER JOIN (
      SELECT SUM((ligne.prix_vente_ttc-ligne.prix_achat_ttc)*ligne.qte-ligne.montant_remise) AS sum_marge,
      SUM(ligne.montant_remise) AS sum_remise,
       document_id FROM ligne_documents ligne
      GROUP BY document_id
    ) AS ligne ON ligne.document_id=documents.id
    WHERE type_doc=? AND document_date BETWEEN ? AND ?
    GROUP BY document_date
  ''',
    [2, startDate, endDate], */
  /* ); */
  return [];
}

Future<List<Map<String, dynamic>>> cumulSaleByProductPeriode(
  String startDate,
  String endDate,
) async {
  /* final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(
    """
    SELECT code_bar,name, SUM(sum_vente) AS vente, 
    SUM(sum_marge) AS marge, SUM(sum_remise) AS sum_remise, 
    SUM(sum_qte) AS sum_qte
    FROM articles
    INNER JOIN (
      SELECT 
      SUM(lignes.prix_vente_ttc*lignes.qte-lignes.montant_remise) AS sum_vente,
      SUM(lignes.montant_remise) AS sum_remise,
      SUM(lignes.qte) AS sum_qte,
      SUM((lignes.prix_vente_ttc-lignes.prix_achat_ttc)*lignes.qte -lignes.montant_remise) AS sum_marge, article_id FROM
      ligne_documents lignes
      INNER JOIN documents ON documents.id=lignes.document_id
      WHERE type_doc=2 AND document_date BETWEEN ? AND ?
      GROUP BY article_id
    ) AS lignes ON lignes.article_id=articles.id
     GROUP BY articles.id ORDER BY sum_qte DESC
    
""",
    [startDate, endDate],
  ); */
  return [];
}
Future<List<Map<String, dynamic>>> cumulSaleByFacturePeriode(
  String startDate,
  String endDate,
  String clientId,
) async {
 /*  var compa=clientId.isNotEmpty?'=':'!=';
  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(
    """
   SELECT document_num, docs.montant_net,document_date, 
   COALESCE(SUM(sum_marge),0) AS marge, 
   SUM(sum_remise) AS remise, clients.denomination AS client
   
   FROM documents docs
    INNER JOIN (
      SELECT SUM((ligne.prix_vente_ttc-ligne.prix_achat_ttc)*ligne.qte-ligne.montant_remise) AS sum_marge,
      SUM(ligne.montant_remise) AS sum_remise,
       document_id FROM ligne_documents ligne
      GROUP BY document_id
    ) AS ligne ON ligne.document_id=docs.id
    INNER JOIN clients ON clients.id=docs.client_id
    WHERE type_doc=? AND client_id $compa ? AND document_date BETWEEN ? AND ?
    GROUP BY docs.id
    
""",
    [2,clientId,startDate, endDate],
  );
  return datas; */
  return [];
}
Future<List<Map<String, dynamic>>> cumulSaleByFactureImpayerPeriode(
  String startDate,
  String endDate,
  String clientId,
) async {
 /*  var compa=clientId.isNotEmpty?'=':'!=';
  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(
    """
   SELECT document_num, docs.montant_net,document_date, 
    COALESCE(SUM(t_montant_doc),0) AS pay, COALESCE(docs.montant_net-SUM(t_montant_doc),0) AS reste,
    clients.denomination AS client
   FROM documents docs
    LEFT JOIN (
      SELECT document_id, SUM(montant) AS t_montant_doc
      FROM reglement_documents
      GROUP BY document_id
    ) AS t_regle_docs ON t_regle_docs.document_id=docs.id

    INNER JOIN clients ON clients.id=docs.client_id
    WHERE type_doc=? AND client_id $compa ? AND document_date BETWEEN ? AND ?
    GROUP BY docs.id
    HAVING reste>0
    
""",
    [2,clientId,startDate, endDate],
  );
  return datas; */
  return [];
}

Future<List<Map<String, dynamic>>> cumulCreanceClient(
) async {
  /* final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery("""
  SELECT 
    clients.denomination, 
    clients.phone_mobil, 
    COALESCE(ventes.s_vente, 0) AS s_vente, 
    COALESCE(retours.s_retour, 0) AS s_retour, 
    COALESCE(regles.t_pay, 0) AS t_pay, 
    (COALESCE(ventes.s_vente, 0) - COALESCE(retours.s_retour, 0) - COALESCE(regles.t_pay, 0)) AS solde
    FROM clients
    LEFT JOIN (
        SELECT COALESCE(SUM(montant_net), 0) AS s_vente, client_id 
        FROM documents 
        WHERE type_doc = 2 
        GROUP BY client_id
    ) AS ventes ON ventes.client_id = clients.id
    LEFT JOIN (
        SELECT COALESCE(SUM(montant_net), 0) AS s_retour, client_id 
        FROM documents 
        WHERE type_doc = 23 
        GROUP BY client_id
    ) AS retours ON retours.client_id = clients.id
    LEFT JOIN (
        SELECT COALESCE(SUM(montant), 0) AS t_pay, client_id 
        FROM reglements 
        GROUP BY client_id
    ) AS regles ON regles.client_id = clients.id
    GROUP BY clients.id
    HAVING solde>0


    """);
  return datas; */
  return [];
}
