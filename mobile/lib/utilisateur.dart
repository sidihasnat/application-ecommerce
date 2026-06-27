import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'dart:io' show HttpDate;

class Utilisateur {
  final String nom;
  final int id;
  final String email;
  final String telephone;
  final String motDePasse;
  final DateTime? date;

  Utilisateur({
    required this.nom,
    required this.id,
    required this.email,
    required this.telephone,
    required this.motDePasse,
    required this.date,
  });

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    DateTime? dateNaissance;

    final raw = json['date_naissance'];
    if (raw is String && raw.isNotEmpty) {
      try {
        dateNaissance = HttpDate.parse(raw);
      } on FormatException {
        try {
          final parser = DateFormat('EEE, dd MMM yyyy HH:mm:ss', 'en_US');
          dateNaissance = parser.parse(raw);
        } catch (e) {
          print('Erreur de parsing de date: $e');
          dateNaissance = null;
        }
      }
    }

    return Utilisateur(
      nom: json['nom']?.toString() ?? 'vide',
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      email: json['email']?.toString() ?? 'vide',
      telephone: json['telephone']?.toString() ?? 'vide',
      motDePasse: json['mot_de_pass']?.toString() ?? 'vide',
      date: dateNaissance,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'id': id,
      'email': email,
      'telephone': telephone,
      'mot_de_pass': motDePasse,
      'date_naissance': date?.toIso8601String(),
    };
  }

  // Méthode pour créer une copie avec des modifications
  Utilisateur copyWith({
    String? nom,
    int? id,
    String? email,
    String? telephone,
    String? motDePasse,
    DateTime? date,
  }) {
    return Utilisateur(
      nom: nom ?? this.nom,
      id: id ?? this.id,
      email: email ?? this.email,
      telephone: telephone ?? this.telephone,
      motDePasse: motDePasse ?? this.motDePasse,
      date: date ?? this.date,
    );
  }

  // Méthode pour formater la date d'affichage
  String get dateFormatted {
    if (date == null) return 'Non définie';
    return DateFormat('dd/MM/yyyy').format(date!);
  }

  // Validation de l'email
  bool get isEmailValid {
    return GetUtils.isEmail(email);
  }

  // Validation du téléphone
  bool get isPhoneValid {
    return GetUtils.isPhoneNumber(telephone);
  }

  // Vérification si l'utilisateur est valide
  bool get isValid {
    return nom.isNotEmpty &&
        nom != 'vide' &&
        email.isNotEmpty &&
        email != 'vide' &&
        isEmailValid;
  }

  @override
  String toString() {
    return 'Utilisateur{nom: $nom, id: $id, email: $email, telephone: $telephone, date: $dateFormatted}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Utilisateur &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// Contrôleur GetX pour gérer l'utilisateur
class UtilisateurController extends GetxController {
  final Rx<Utilisateur?> utilisateurActuel = Rx<Utilisateur?>(null);
  final RxList<Utilisateur> utilisateurs = <Utilisateur>[].obs;
  final RxBool isLoading = false.obs;

  // Getter pour l'utilisateur actuel
  Utilisateur? get currentUser => utilisateurActuel.value;

  // Setter pour l'utilisateur actuel
  void setCurrentUser(Utilisateur? user) {
    utilisateurActuel.value = user;
  }

  // Vérifier si un utilisateur est connecté
  bool get isLoggedIn => utilisateurActuel.value != null;

  // Mettre à jour l'utilisateur actuel
  void updateCurrentUser({
    String? nom,
    String? email,
    String? telephone,
    String? motDePasse,
    DateTime? date,
  }) {
    if (utilisateurActuel.value != null) {
      utilisateurActuel.value = utilisateurActuel.value!.copyWith(
        nom: nom,
        email: email,
        telephone: telephone,
        motDePasse: motDePasse,
        date: date,
      );
    }
  }

  // Ajouter un utilisateur à la liste
  void addUtilisateur(Utilisateur utilisateur) {
    utilisateurs.add(utilisateur);
  }

  // Supprimer un utilisateur de la liste
  void removeUtilisateur(int id) {
    utilisateurs.removeWhere((user) => user.id == id);
  }

  // Trouver un utilisateur par ID
  Utilisateur? findUtilisateurById(int id) {
    try {
      return utilisateurs.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }

  // Déconnexion
  void logout() {
    utilisateurActuel.value = null;
    // Optionnel: effacer les données locales
  }

  // Charger les utilisateurs depuis une API
  Future<void> loadUtilisateurs() async {
    isLoading.value = true;
    try {
      // Ici vous pouvez appeler votre API
      // List<Utilisateur> users = await UtilisateurService.getAll();
      // utilisateurs.assignAll(users);
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de charger les utilisateurs: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}

// Service pour les opérations API (optionnel)
class UtilisateurService extends GetxService {
  static const String baseUrl = 'http://127.0.0.1:5000';

  // Exemple de méthode pour récupérer un utilisateur
  static Future<Utilisateur?> getUtilisateur(int id) async {
    try {
      // Implémentation de l'appel API
      // final response = await http.get(Uri.parse('$baseUrl/utilisateur/$id'));
      // if (response.statusCode == 200) {
      //   return Utilisateur.fromJson(json.decode(response.body));
      // }
      return null;
    } catch (e) {
      print('Erreur lors de la récupération de l\'utilisateur: $e');
      return null;
    }
  }

  // Exemple de méthode pour mettre à jour un utilisateur
  static Future<bool> updateUtilisateur(Utilisateur utilisateur) async {
    try {
      // Implémentation de l'appel API
      // final response = await http.put(
      //   Uri.parse('$baseUrl/utilisateur/${utilisateur.id}'),
      //   headers: {'Content-Type': 'application/json'},
      //   body: json.encode(utilisateur.toJson()),
      // );
      // return response.statusCode == 200;
      return true;
    } catch (e) {
      print('Erreur lors de la mise à jour de l\'utilisateur: $e');
      return false;
    }
  }
}