/* import 'dart:io' as io;

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:whataa/controllers/article_controller.dart';

class DatabaseHelper {
  // returns the instance of DatabaseHelper
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  // reference to the database marked as private
  static Database? _database;

  // factory method that returns an instance of DatabaseHelper
  // to ensure that DatabaseHelper has only one instance in the application
  DatabaseHelper._privateConstructor();

  // get the database, if it is not initialized, initialize it first
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();

    return _database!;
  }

  Future<Database> _initDatabase() async {
    // initialize the ffi loader to ensure that sqlite will work
    sqfliteFfiInit();

    // create path to store the database
    final io.Directory appDirectory = await getApplicationDocumentsDirectory();
    String dbPath = p.join(
      appDirectory.path,
      'databases',
      'whataastock_data.db',
    );

    final dbFactory = databaseFactoryFfi;

    // Open the database and return the reference
    return await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(version: 2, 
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      ),
    );
  }
// Upgrade logic (existing database)
Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
  if (oldVersion < 2) {
    // Add a new column if it doesn’t already exist
    await db.execute('ALTER TABLE articles ADD COLUMN stock REAL DEFAULT 0');
    //await addStockcal();
  }
}
Future<void> _onCreate(Database db, int version) async {
  await db.execute("PRAGMA foreign_keys = ON;");
  await db.execute("""
    CREATE TABLE IF NOT EXISTS users(
      id TEXT PRIMARY KEY,
      name TEXT,
      phone TEXT,
      email TEXT,
      password TEXT,
      boutique_id TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      role_id INTEGER,
      statut INTEGER,
      depot_id TEXT DEFAULT "",
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS fournisseurs(
      id TEXT PRIMARY KEY,
      code TEXT,
      denomination TEXT,
      nb_commerce TEXT,
      nb_contribuable TEXT,
      address_phy TEXT,
      boite_postale TEXT,
      phone_fix TEXT,
      phone_mobil TEXT,
      faxe TEXT,
      address_mail TEXT,
      boutique_id INTEGER,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise Integer
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS clients(
      id TEXT PRIMARY KEY,
      code TEXT,
      denomination TEXT,
      nb_commerce TEXT,
      nb_contribuable TEXT,
      address_phy TEXT,
      boite_postale TEXT,
      phone_fix TEXT,
      phone_mobil TEXT,
      faxe TEXT,
      address_mail TEXT,
      boutique_id INTEGER,
      defaut INTEGER,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise Integer
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS documents(
      id TEXT PRIMARY KEY,
      document_num TEXT,
      fournisseur_id TEXT,
      client_id TEXT,
      document_date TEXT,
      depot_id TEXT,
      commentaire TEXT,
      type_doc INTEGER,
      nombre_article REAL,
      montant_ttc REAL,
      taux_remise REAL,
      montant_remise REAL,
      montant_client REAL,
      montant_net REAL,
      montant_tva REAL,
      montant_airsi REAL,
      boutique_id INTEGER,
      attente INTEGER,
      regler INTEGER, 
      doc_parent_id TEXT,
      doc_fils_id TEXT,
      user_id TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise Integer,
      FOREIGN KEY (fournisseur_id) REFERENCES fournisseurs(id) ON DELETE SET NULL,
      FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL,
      FOREIGN KEY (depot_id) REFERENCES depots(id) ON DELETE SET NULL,
      FOREIGN KEY (boutique_id) REFERENCES boutiques(id) ON DELETE CASCADE,
      FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS ligne_documents(
      id TEXT PRIMARY KEY,
      document_id TEXT,
      article_id INTEGER,
      prix_achat_ttc REAL,
      qte INTEGER,
      qte_mvt_stock REAL,
      prix_vente_ttc REAL,
      taux_remise REAL,
      montant_ttc REAL,
      montant_remise REAL,
      montant_net REAL,
      prix_vente_standard REAL,
      prix_achat_standard REAL,
      achever INTEGER,
      qte_last_stock REAL,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise Integer,
      FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE,
      FOREIGN KEY (article_id) REFERENCES articles(id) ON DELETE CASCADE
    )
  """);
  await db.execute("""
    CREATE TABLE reglements(
      id TEXT PRIMARY KEY,
      user_id INTEGER,
      client_id TEXT,
      fournisseur_id TEXT,
      document_id TEXT,
      boutique_id TEXT,
      caisse_id TEXT,
      reglement_num TEXT,
      reglement_date TEXT,
      commentaire TEXT,
      montant REAL,
      mode_paiement_id TEXT, 
      reference TEXT, 
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise Integer,
      FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE,
      FOREIGN KEY (fournisseur_id) REFERENCES fournisseurs(id) ON DELETE CASCADE,
      FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE,
      FOREIGN KEY (caisse_id) REFERENCES caisses(id) ON DELETE CASCADE,
      FOREIGN KEY (boutique_id) REFERENCES boutiques(id) ON DELETE CASCADE,
      FOREIGN KEY (mode_paiement_id) REFERENCES mode_paiements(id) ON DELETE CASCADE
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS articles(
      id TEXT PRIMARY KEY,
      compagny_id TEXT,
      code TEXT,
      code_bar TEXT,
      name TEXT,
      sous_famille_id TEXT,
      marque_id TEXT,
      unite_id TEXT,
      alert_stock INTEGER,
      is_stock INTEGER,
      stock REAL DEFAULT 0,
      image TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS familles(
      id TEXT PRIMARY KEY,
      code TEXT,
      compagny_id TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      name TEXT,
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS sous_familles(
      id TEXT PRIMARY KEY,
      code TEXT,
      name TEXT,
      famille_id TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS marques(
      id TEXT PRIMARY KEY,
      code TEXT,
      compagny_id TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      name TEXT,
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS unites(
      id TEXT PRIMARY KEY,
      code TEXT,
      compagny_id TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      name TEXT,
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS mode_paiements(
      id TEXT PRIMARY KEY,
      name TEXT,
      compagny_id TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS caisses(
      id TEXT PRIMARY KEY,
      code TEXT,
      name TEXT,
      boutique_id TEXT,
      statut INTEGER,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS depenses(
      id TEXT PRIMARY KEY,
      code TEXT,
      date_depense TEXT,
      comment TEXT,
      type_depense_id TEXT,
      user_id TEXT,
      caisse_id TEXT,
      montant TEXT,
      mode_paiement_id TEXT,
      ref_piece TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS type_depenses(
      id TEXT PRIMARY KEY,
      code TEXT,
      name TEXT,
      boutique_id TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS compagnies(
      id TEXT PRIMARY KEY,
      denomination TEXT,
      cigle TEXT,
      date_created TEXT,
      capital_so TEXT DEFAULT 'FCFA',
      statut_juridique_id INTEGER,
      nb_contribuable TEXT,
      nb_commerce TEXT, 
      secteur_act TEXT,
      responsable TEXT, 
      address_phy TEXT,
      phone_fix TEXT,
      phone_mobil TEXT, 
      taux_tva INTEGER,
      taux_airsi INTEGER,
      address_mail TEXT,
      logo TEXT,
      sale_negative INTEGER,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS admins(
      id TEXT PRIMARY KEY,
      name TEXT,
      email TEXT,
      password TEXT,
      phone TEXT,
      compagny_id TEXT,
      synchronise INTEGER
    )
  """);

  await db.execute("""
    CREATE TABLE IF NOT EXISTS reglement_documents(
      id TEXT PRIMARY KEY,
      reglement_id TEXT,
      document_id TEXT,
      montant TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS depots(
      id TEXT PRIMARY KEY,
      code TEXT,
      name TEXT,
      boutique_id TEXT,
      defaut INTEGER,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS boutiques(
      id TEXT PRIMARY KEY,
      compagny_id TEXT,
      code TEXT,
      name TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise INTEGER
    )
  """);
  await db.execute("""
    CREATE TABLE IF NOT EXISTS article_boutiques(
      id TEXT PRIMARY KEY,
      article_id TEXT,
      boutique_id TEXT,
      price_buy REAL,
      price_seller REAL,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      synchronise INTEGER
    )
  """);

  // Add indexes for foreign keys
  // Index on users table for foreign keys
  await db.execute("CREATE INDEX IF NOT EXISTS idx_users_boutique_id ON users(boutique_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_users_depot_id ON users(depot_id);");

  // Index on documents table for foreign keys
  await db.execute("CREATE INDEX IF NOT EXISTS idx_documents_fournisseur_id ON documents(fournisseur_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_documents_client_id ON documents(client_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_documents_depot_id ON documents(depot_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_documents_boutique_id ON documents(boutique_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_documents_user_id ON documents(user_id);");

  // Index on ligne_documents table for foreign keys
  await db.execute("CREATE INDEX IF NOT EXISTS idx_ligne_documents_document_id ON ligne_documents(document_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_ligne_documents_article_id ON ligne_documents(article_id);");

  // Index on reglements table for foreign keys
  await db.execute("CREATE INDEX IF NOT EXISTS idx_reglements_client_id ON reglements(client_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_reglements_fournisseur_id ON reglements(fournisseur_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_reglements_document_id ON reglements(document_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_reglements_caisse_id ON reglements(caisse_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_reglements_boutique_id ON reglements(boutique_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_reglements_mode_paiement_id ON reglements(mode_paiement_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_reglements_user_id ON reglements(user_id);");

  // Index on articles table for foreign keys
  await db.execute("CREATE INDEX IF NOT EXISTS idx_articles_sous_famille_id ON articles(sous_famille_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_articles_marque_id ON articles(marque_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_articles_unite_id ON articles(unite_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_articles_compagny_id ON articles(compagny_id);");

  // Index on sous_familles table for foreign key
  await db.execute("CREATE INDEX IF NOT EXISTS idx_sous_familles_famille_id ON sous_familles(famille_id);");
  
  // Index on caisses table for foreign key
  await db.execute("CREATE INDEX IF NOT EXISTS idx_caisses_boutique_id ON caisses(boutique_id);");

  // Index on depenses table for foreign keys
  await db.execute("CREATE INDEX IF NOT EXISTS idx_depenses_type_depense_id ON depenses(type_depense_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_depenses_user_id ON depenses(user_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_depenses_caisse_id ON depenses(caisse_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_depenses_mode_paiement_id ON depenses(mode_paiement_id);");

  // Index on boutiques table for foreign key
  await db.execute("CREATE INDEX IF NOT EXISTS idx_boutiques_compagny_id ON boutiques(compagny_id);");

  // Index on article_boutiques table for foreign keys
  await db.execute("CREATE INDEX IF NOT EXISTS idx_article_boutiques_article_id ON article_boutiques(article_id);");
  await db.execute("CREATE INDEX IF NOT EXISTS idx_article_boutiques_boutique_id ON article_boutiques(boutique_id);");
}

}
 */