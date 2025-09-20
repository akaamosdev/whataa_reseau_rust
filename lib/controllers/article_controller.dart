import 'package:whataa/data_helpers/dbase_second.dart';
import 'package:whataa/models/article/article.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<int> articleInsert(Article article) async {
/*   final db = await DatabaseHelper.instance.database;
  return db.insert(
    "articles",
    article.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

Future<int> articleUpdate(Article article) async {
/*   final db = await DatabaseHelper.instance.database;
  return db.update(
    "articles",
    article.toMap(),
    where: 'id=?',
    whereArgs: [article.id],
    conflictAlgorithm: ConflictAlgorithm.replace,
  ); */
  return 0;
}

Future<List<Map<String, dynamic>>> articleComptoirs(
  String search,
  String depotId,
  String barcode,
) async {
  final comparator = depotId.isNotEmpty ? '=' : '!=';
  var compBarcode = "";
  var params = ['%$search%', '%$search%'];
  if (barcode.isNotEmpty) {
    compBarcode = "AND code_bar=?";
    params.add(barcode);
  }

  /* final db = await DatabaseHelper.instance.database;
  final List<Map<String, dynamic>> maps = await db.rawQuery('''
  SELECT arts.id,arts.name, prices.price_buy, prices.price_seller,arts.is_stock, arts.image,
    COALESCE(ligne_documents.stock,0) AS stock FROM articles arts
    INNER JOIN article_boutiques AS prices ON prices.article_id=arts.id
    LEFT JOIN (
    SELECT ligne_documents.id,article_id, SUM(qte_mvt_stock) AS stock FROM ligne_documents
    INNER JOIN documents ON documents.id=ligne_documents.document_id
    WHERE documents.depot_id$comparator'$depotId'
    GROUP BY article_id
  ) AS ligne_documents ON ligne_documents.article_id=arts.id
    WHERE  (code LIKE ? OR name LIKE ?)  $compBarcode
    
    GROUP BY arts.id LIMIT 24
  ''', params);
  return maps; */
   return [];
}

Future<List<Article>> articleFilter(String search) async {
/*   final db = await DatabaseHelper.instance.database;
  final List<Map<String, dynamic>> maps = await db.query(
    'articles',
    where: 'famille LIKE ? OR code LIKE ? OR code_bar LIKE ? ',
    whereArgs: ['%$search%', '%$search%', '%$search%'],
  );

  return List.generate(maps.length, (index) {
    return Article(
      id: maps[index]['id'],
      code: maps[index]['code'] as String,
      code_bar: maps[index]['code_bar'] as String,
      name: maps[index]['name'] as String,
      is_stock: maps[index]['is_stock'] as int,
      synchronise: 0,
    );
  }); */
   return [];
}

//all get data
Future<List<Map<String, dynamic>>> articleAll(
  String search,
  String depotId,
) async {
  final comparator = depotId.isNotEmpty ? '=' : '!=';
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT arts.id,arts.code, arts.name,arts.code_bar, prices.price_buy, prices.price_seller,
  sous_familles.name AS famille,arts.is_stock,
 COALESCE(ligne_documents.stock,0) AS stock FROM articles  arts
  INNER JOIN sous_familles ON sous_familles.id=arts.sous_famille_id
  INNER JOIN article_boutiques AS prices ON prices.article_id=arts.id
  LEFT JOIN (
    SELECT ligne_documents.id,article_id, SUM(qte_mvt_stock) AS stock FROM ligne_documents
    INNER JOIN documents ON documents.id=ligne_documents.document_id
    WHERE documents.depot_id$comparator'$depotId'
    GROUP BY article_id
  ) AS ligne_documents ON ligne_documents.article_id=arts.id
  WHERE arts.code LIKE '%$search%' OR arts.code_bar LIKE '%$search%' OR arts.name LIKE '%$search%'
  GROUP BY arts.id  ORDER BY arts.created_at DESC
  LIMIT 25
  
  ''');
  return datas; */
   return [];
}

Future<List<Map<String, dynamic>>> articlePaginate(
  int offset,
  String search,
  String depotId,
) async {
  final comparator = depotId.isNotEmpty ? '=' : '!=';
  /* final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(
    '''
  SELECT 
  arts.id,
  arts.code, 
  arts.name,
  arts.code_bar, 
  prices.price_buy, 
  prices.price_seller,
  sous_familles.name AS famille,
  prices.id AS article_boutiq_id,
  arts.is_stock,
 COALESCE(st_mvts.stock,0) AS stock
 FROM articles  arts
  INNER JOIN sous_familles ON sous_familles.id=arts.sous_famille_id
  INNER JOIN article_boutiques AS prices ON prices.article_id=arts.id
  LEFT JOIN (
    SELECT 
    lgs.id,lgs.article_id, 
    SUM(qte_mvt_stock) AS stock 
    FROM ligne_documents AS lgs
    INNER JOIN documents AS ds ON ds.id=lgs.document_id
    WHERE ds.depot_id$comparator'$depotId'
    GROUP BY lgs.article_id
  ) AS st_mvts ON st_mvts.article_id=arts.id
  WHERE arts.code LIKE ? OR arts.code_bar LIKE ? OR arts.name LIKE ?
  GROUP BY arts.id  ORDER BY arts.created_at DESC
  LIMIT 25 OFFSET $offset
  
  ''',
    ['%$search%', '%$search%', '%$search%'],
  );
  return datas; */
   return [];
}

//export article
Future<List<Map<String, dynamic>>> exportArticleStock(String depotId) async {
  final comparator = depotId.isNotEmpty ? '=' : '!=';
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT 
  articles.id, articles.name, articles.code, articles.code_bar, prices.price_buy, prices.price_seller,
   sous_familles.name AS famille, 
  COALESCE(ligne_documents.stock,0) AS stock FROM articles 
  INNER JOIN sous_familles ON sous_familles.id=articles.sous_famille_id
  INNER JOIN article_boutiques AS prices ON prices.article_id=articles.id
  LEFT JOIN (
    SELECT ligne_documents.id,article_id, SUM(qte_mvt_stock) AS stock FROM ligne_documents
    INNER JOIN documents ON documents.id=ligne_documents.document_id
    WHERE documents.depot_id$comparator'$depotId'
    GROUP BY article_id
  ) AS ligne_documents ON ligne_documents.article_id=articles.id
  GROUP BY articles.id ORDER BY ligne_documents.stock ASC
  
  ''');
  return datas; */
   return [];
}

Future<List<Map<String, dynamic>>> articleSearch(
  String search,
  String depotId,
) async {
  final comparator = depotId.isNotEmpty ? '=' : '!=';
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery(
    '''
  SELECT 
  arts.id,
  arts.code, 
  arts.name,
  arts.code_bar, 
  prices.price_buy, 
  prices.price_seller,
  sous_familles.name AS famille,
  arts.is_stock,
 COALESCE(st_mvts.stock,0) AS stock
 FROM articles  arts
  INNER JOIN sous_familles ON sous_familles.id=arts.sous_famille_id
  INNER JOIN article_boutiques AS prices ON prices.article_id=arts.id
  LEFT JOIN (
    SELECT 
    lgs.id,lgs.article_id, 
    SUM(qte_mvt_stock) AS stock 
    FROM ligne_documents AS lgs
    INNER JOIN documents AS ds ON ds.id=lgs.document_id
    WHERE ds.depot_id$comparator'$depotId'
    GROUP BY lgs.article_id
  ) AS st_mvts ON st_mvts.article_id=arts.id
  WHERE arts.code LIKE ? OR arts.code_bar LIKE ? OR arts.name LIKE ?
  GROUP BY arts.id  ORDER BY arts.created_at DESC
  LIMIT 25
  
  ''',
    ['%$search%', '%$search%', '%$search%'],
  );
  return datas; */
   return [];
}

//article by
Future<Map<String, dynamic>> articleById(String article) async {
 /*  final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT articles.*, 
  prices.price_buy, prices.price_seller,
  familles.id AS famille_id,COALESCE(SUM(ligne_documents.qte_mvt_stock),0) AS stock  FROM articles 
  INNER JOIN sous_familles ON sous_familles.id=articles.sous_famille_id
  INNER JOIN familles ON familles.id=sous_familles.famille_id
  INNER JOIN article_boutiques AS prices ON prices.article_id=articles.id
  LEFT JOIN ligne_documents ON ligne_documents.article_id=articles.id
  WHERE articles.id='$article'
  
  ''');
  return datas[0]; */
  return {};
}

Future<Map<String, dynamic>> getarticleOnlyByCodeBar(String codeBar) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT articles.id AS articleId FROM articles 
  WHERE articles.code_bar='$codeBar'
  
  ''');
  return datas.isNotEmpty ? datas[0] : {}; */
  return {};
}

//article stock by
Future<double> articleStockById(String article) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT SUM(ligne_documents.qte_mvt_stock) AS stock  FROM articles 
  LEFT JOIN ligne_documents ON ligne_documents.article_id=articles.id
  WHERE articles.id='$article'
  
  ''');
  double stock =
      datas.isNotEmpty ? double.parse(datas[0]["stock"]!.toString()) : 0;
  return stock; */
  return 0;
}

//article stock by
Future<double> articleStockWithoutDocId(String articleId, String docId) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT COALESCE(SUM(ligne_documents.qte_mvt_stock),0) AS stock  FROM articles 
  LEFT JOIN ligne_documents ON ligne_documents.article_id=articles.id
  WHERE articles.id='$articleId' AND document_id !='$docId'
  GROUP BY articles.id
  
  ''');
  double stock =
      datas.isNotEmpty ? double.parse(datas[0]["stock"]!.toString()) : 0;
  return stock; */
  return 0;
}

Future<double> articleStockId(String articleId) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT COALESCE(SUM(ligne_documents.qte_mvt_stock),0) AS stock  FROM articles 
  LEFT JOIN ligne_documents ON ligne_documents.article_id=articles.id
  WHERE articles.id='$articleId' GROUP BY articles.id
  
  ''');
  double stock =
      datas.isNotEmpty ? double.parse(datas[0]["stock"]!.toString()) : 0;
  return stock; */
  return 0;
}

Future<void> dropAllTable() async {
/*   List<String> tables = [
    'users',
    'documents',
    'ligne_documents',
    'reglements',
    'articles',
  ];
  final db = await DatabaseHelper.instance.database;
  for (var tab in tables) {
    await db.execute('DROP TABLE IF EXISTS $tab');
  }
  await db.close(); */
}

//get article all
Future<List<Map<String, dynamic>>> articleAllId() async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT arts.id AS artId, 
  COALESCE(SUM(ligne_documents.qte_mvt_stock),0) AS stock
  FROM articles arts
  LEFT JOIN ligne_documents ON ligne_documents.article_id=arts.id
  GROUP BY arts.id
''');
  return datas; */
   return [];
}

//get only article for reset stock
///
///
Future<List<Map<String, dynamic>>> articleOnlyResetStockId(
  List<String> articleId,
) async {
/*   final db = await DatabaseHelper.instance.database;
  String articleIdString = articleId.map((id) => "'$id'").join(',');
  var datas = await db.rawQuery('''
  SELECT arts.id AS artId, 
  COALESCE(SUM(ligne_documents.qte_mvt_stock),0) AS stock
  FROM articles arts
  LEFT JOIN ligne_documents ON ligne_documents.article_id=arts.id
  WHERE arts.id IN ($articleIdString)
  GROUP BY arts.id
''');
  return datas; */
   return [];
}

Future<List<String>> articleDocIds(String documentId) async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT article_id
  FROM ligne_documents
  LEFT JOIN documents ON ligne_documents.document_id=documents.id
  WHERE document_id='$documentId'
  GROUP BY article_id
''');
  List<String> artIds =
      datas.map((row) => row['article_id'] as String).toList();

  return artIds; */
   return [];
}

//
Future<List<Map<String, dynamic>>> articleAllSelects() async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = db.rawQuery('''
SELECT articles.id AS artId, articles.name AS artName FROM articles 
''');
  return datas; */
   return [];
}

//update column stock in articles
Future<void> addStockcal() async {
/*   final db = await DatabaseHelper.instance.database;
  var datas = await db.rawQuery('''
  SELECT articles.id AS artId,COALESCE(SUM(qte_mvt_stock),0) AS stock_mvt FROM articles 
  LEFT JOIN ligne_documents lgs ON lgs.article_id=articles.id 
  GROUP BY articles.id
''');
  await db.transaction((act) async {
    final batch = act.batch();
    for (var art in datas) {
      batch.update("articles", {"stock":art['stock_mvt']}, where: "id=?", whereArgs: [art['artId']]);
    }
    await batch.commit(noResult: true);
  }); */
   //return [];
}
