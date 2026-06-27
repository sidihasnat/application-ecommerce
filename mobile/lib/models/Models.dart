class Produit {
  final int id;
  final String nom;
  final String image;  // correspond à url_image en base
  final double prix;
  final double note;
  final int nb;
  final String age;
  final String genre;
  final String couleur;
  final String taille;
  final int reduction;
  final String? dateAjout;
  final String? dateRemise;

  Produit({
    required this.id,
    required this.nom,
    required this.image,
    required this.prix,
    required this.note,
    required this.nb,
    required this.age,
    required this.genre,
    required this.couleur,
    required this.taille,
    required this.reduction,
    this.dateAjout,
    this.dateRemise,
  });

  factory Produit.fromJson(Map<String, dynamic> json) {
    return Produit(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      nom: json['nom']?.toString() ?? '',
      image: json['url_image']?.toString() ?? '',
      prix: json['prix'] is double ? json['prix'] : double.tryParse(json['prix'].toString()) ?? 0.0,
      note: json['note'] is double ? json['note'] : double.tryParse(json['note'].toString()) ?? 0.0,
      nb: json['nb'] is int ? json['nb'] : int.tryParse(json['nb'].toString()) ?? 0,
      age: json['age']?.toString() ?? '',
      genre: json['genre']?.toString() ?? '',
      couleur: json['couleur']?.toString() ?? '',
      taille: json['taille']?.toString() ?? '',
      reduction: json['reduction'] is int ? json['reduction'] : int.tryParse(json['reduction'].toString()) ?? 0,
      dateAjout: json['date_ajout']?.toString(),
      dateRemise: json['dateRemise']?.toString(),
    );
  }


  factory Produit.fromMap(Map<String, dynamic> map) {
    return Produit(
      id: map['id'] is int ? map['id'] : int.tryParse(map['id'].toString()) ?? 0,
      nom: map['nom']?.toString() ?? '',
      image: map['url_image']?.toString() ?? '',
      prix: map['prix'] is double ? map['prix'] : double.tryParse(map['prix'].toString()) ?? 0.0,
      note: map['note'] is double ? map['note'] : double.tryParse(map['note'].toString()) ?? 0.0,
      nb: map['nb'] is int ? map['nb'] : int.tryParse(map['nb'].toString()) ?? 0,
      age: map['age']?.toString() ?? '',
      genre: map['genre']?.toString() ?? '',
      couleur: map['couleur']?.toString() ?? '',
      taille: map['taille']?.toString() ?? '',
      reduction: map['reduction'] is int ? map['reduction'] : int.tryParse(map['reduction'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toMap({bool includeDates = true}) {
    final map = {
      'id': id,
      'nom': nom,
      'url_image': image,
      'prix': prix,
      'note': note,
      'nb': nb,
      'age': age,
      'genre': genre,
      'couleur': couleur,
      'taille': taille,
      'reduction': reduction,
    };

    if (includeDates) {
      if (dateAjout != null) map['date_ajout'] = dateAjout as Object;
      if (dateRemise != null) map['dateRemise'] = dateRemise as Object;
    }

    return map;
  }

}




// class Produit {
//   final int id;
//   final String nom;
//   final String image;
//   final double prix;
//   final double note;
//   final int nb;
//   final String age;
//   final String genre;
//   final String couleur;
//   final String taille;
//   final int reduction;
//
//   Produit({
//     required this.id,
//     required this.nom,
//     required this.image,
//     required this.prix,
//     required this.note,
//     required this.nb,
//     required this.age,
//     required this.genre,
//     required this.couleur,
//     required this.taille,
//     required this.reduction,
//   });
//
//   factory Produit.fromJson(Map<String, dynamic> json) {
//     return Produit(
//       id: json['id'],
//       nom: json['nom'],
//       image: json['url_image'],
//       prix: double.tryParse(json['prix'].toString()) ?? 0.0,
//       note: double.tryParse(json['note'].toString()) ?? 0.0,
//       nb: int.tryParse(json['nb'].toString()) ?? 0,
//       genre: json['genre'],
//       age: json['age'],
//       couleur: json['couleur'],
//       taille: json['taille'],
//       reduction: json['reduction'],
//     );
//   }
// }