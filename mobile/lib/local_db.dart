import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'models/Models.dart';

class Utilisateur {
  final int id;
  final String? nom;
  final String? email;
  final String? telephone;
  final String? motDePass;
  final String? nomBoutique;
  final String? adresseBoutique;
  final int? vipNiveau;
  final String? dateExp;
  final int solde;

  Utilisateur({
    required this.id,
    this.nom,
    this.email,
    this.telephone,
    this.motDePass,
    this.nomBoutique,
    this.adresseBoutique,
    this.vipNiveau,
    this.dateExp,
    required this.solde,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'email': email,
      'telephone': telephone,
      'mot_de_pass': motDePass,
      'nomBoutique': nomBoutique,
      'adresseBoutique': adresseBoutique,
      'vip_niveau': vipNiveau,
      'date_exp': dateExp,
      'solde': solde,
    };
  }

  factory Utilisateur.fromMap(Map<String, dynamic> map) {
    return Utilisateur(
      id: map['id'],
      nom: map['nom'],
      email: map['email'],
      telephone: map['telephone'],
      motDePass: map['mot_de_pass'],
      nomBoutique: map['nomBoutique'],
      adresseBoutique: map['adresseBoutique'],
      vipNiveau: map['vip_niveau'],
      dateExp: map['date_exp'],
      solde: map['solde'],
    );
  }
}

class Review {
  final int id;
  final int? note;
  final String? commentaire;
  final String? date; // Représentée en chaîne (format ISO ou SQL: yyyy-MM-dd HH:mm:ss)
  final int? idUtilisateur;
  final int? idProduit;

  Review({
    required this.id,
    this.note,
    this.commentaire,
    this.date,
    this.idUtilisateur,
    this.idProduit,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'note': note,
      'commentaire': commentaire,
      'date': date,
      'id_utilisateur': idUtilisateur,
      'id_produit': idProduit,
    };
  }

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: map['id'],
      note: map['note'],
      commentaire: map['commentaire'],
      date: map['date'],
      idUtilisateur: map['id_utilisateur'],
      idProduit: map['id_produit'],
    );
  }
}

class LocalDB {
  static Database? _db;

  static Future<void> initDB() async {
    if (_db != null) return;
    String path = join(await getDatabasesPath(), 'app_data.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE utilisateur(
            id INTEGER PRIMARY KEY,
            nom TEXT,
            email TEXT,
            telephone TEXT,
            mot_de_pass TEXT,
            nomBoutique TEXT,
            adresseBoutique TEXT,
            vip_niveau INTEGER,
            date_exp TEXT,
            solde INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE review (
  id INTEGER PRIMARY KEY,
  note INTEGER,
  commentaire TEXT,
  date TEXT,
  id_utilisateur INTEGER,
  id_produit INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE produit (
            id INTEGER PRIMARY KEY,
            id_vendeur INTEGER,
            nom TEXT,
            prix REAL,
            url_image TEXT,
            genre TEXT,
            age TEXT,
            taille TEXT,
            reduction INTEGER,
            couleur TEXT,
            note REAL DEFAULT 0,
            nb INTEGER DEFAULT 0,
            status TEXT
         )

        ''');
      },
    );
  }

  static Future<void> insertUtilisateur(Utilisateur u) async {
    final db = _db;
    if (db == null) return;
    await db.insert('utilisateur', u.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<Utilisateur?> getUtilisateurById(int id) async {
    final db = _db;
    if (db == null) return null;
    final result = await db.query('utilisateur', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) return Utilisateur.fromMap(result.first);
    return null;
  }

  static Future<void> insertProduits(List<Produit> produits) async {
    final db = _db;
    if (db == null) return;
    for (var p in produits) {
      await db.insert('produit', p.toMap(includeDates: false),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }
  static Future<void> insertProduit(Produit p) async {
    final db = _db;
    if (db == null) return;
    await db.insert('produit', p.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<Produit>> getAllProduits() async {
    final db = _db;
    if (db == null) return [];
    final result = await db.query('produit');
    return result.map((p) => Produit.fromMap(p)).toList();
  }

  static Future<List<Produit>> getRecentProduits() async {
    final db = _db!;
    final result = await db.query(
      'produit',
      orderBy: 'id DESC',
      limit: 20,
    );
    return result.map((e) => Produit.fromMap(e)).toList();
  }

  static Future<List<Produit>> getTopProduits() async {
    final db = _db!;
    final result = await db.query(
      'produit',
      orderBy: 'note DESC',
      limit: 20,
    );
    return result.map((e) => Produit.fromMap(e)).toList();
  }

  static Future<void> insertReview(Review review) async {
    final db = _db;
    if (db == null) return;
    await db.insert(
      'review',
      review.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Review>> getReviewsByProduit(int idProduit) async {
    final db = _db;
    if (db == null) return [];
    final result = await db.query(
      'review',
      where: 'id_produit = ?',
      whereArgs: [idProduit],
    );
    return result.map((r) => Review.fromMap(r)).toList();
  }


}
