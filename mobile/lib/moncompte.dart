import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'utilisateur.dart';
import 'package:intl/intl.dart';

class MonComptePage extends StatefulWidget {
  final int? userId;

  const MonComptePage({Key? key, this.userId}) : super(key: key);

  @override
  State<MonComptePage> createState() => _MonComptePageState();
}

class _MonComptePageState extends State<MonComptePage> {
  late Future<Utilisateur> _futureUtilisateur;
  late int userId;

  @override
  void initState() {
    super.initState();

    userId = widget.userId ??
        (Get.arguments as int?) ??
        35;

    _futureUtilisateur = fetchUtilisateur();
  }

  Future<Utilisateur> fetchUtilisateur() async {
    try {
      final response = await http.get(
        Uri.parse('https://louly.pythonanywhere.com/utilisateur/$userId'),
      );

      if (response.statusCode == 200) {
        return Utilisateur.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Erreur ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  void _refreshData() {
    setState(() {
      _futureUtilisateur = fetchUtilisateur();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text('MON COMPTE'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: FutureBuilder<Utilisateur>(
        future: _futureUtilisateur,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.black,),
                  SizedBox(height: 16),
                  Text('Chargement des données...'),
                ],
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Erreur : ${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshData,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasData) {
            final user = snapshot.data!;
            return _buildUserProfile(user);
          } else {
            return const Center(child: Text('Aucune donnée disponible.'));
          }
        },
      ),
    );
  }

  Widget _buildUserProfile(Utilisateur user) {
    final dateNaissance = user.date != null
        ? DateFormat('dd/MM/yyyy').format(user.date!)
        : 'Non renseignée';

    return RefreshIndicator(
      onRefresh: () async {
        _refreshData();
        // Attendre un peu pour que l'animation soit visible
        await Future.delayed(const Duration(milliseconds: 300));
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Avatar et nom
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.blue.shade100,
                  child: const Icon(
                    Icons.person,
                    size: 60,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user.nom,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Bon retour !',
                  style: TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 30),

                // Informations utilisateur
                champUtilisateur(Icons.person, 'Nom', user.nom),
                champUtilisateur(Icons.date_range, 'Date de naissance', dateNaissance),
                champUtilisateur(Icons.star_border, 'ID', user.id.toString()),
                champUtilisateur(Icons.email, 'Email', user.email),
                champUtilisateur(Icons.phone, 'Téléphone', user.telephone ?? 'Non renseigné'),
                champUtilisateur(Icons.lock_outline, 'Mot de passe', _maskPassword(user.motDePasse)),

              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget champUtilisateur(IconData icon, String label, String valeur) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 24,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    valeur.isNotEmpty ? valeur : 'Non renseigné',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _maskPassword(String password) {
    if (password.isEmpty) return 'Non défini';
    return '•' * password.length;
  }
}

// Version alternative avec GetX Controller (optionnelle)
class MonCompteController extends GetxController {
  late int userId;
  final Rxn<Utilisateur> userData = Rxn<Utilisateur>();
  final RxBool isLoading = true.obs;

  MonCompteController({int? userId}) {
    this.userId = userId ?? 35;
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is int) {
      userId = Get.arguments;
    }
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    try {
      isLoading.value = true;
      final response = await http.get(
        Uri.parse('https://louly.pythonanywhere.com/utilisateur/$userId'),
      );

      if (response.statusCode == 200) {
        userData.value = Utilisateur.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Erreur ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de charger les données: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void refreshData() => fetchUserData();

  void goToModifierProfile() {
    Get.toNamed('/modifier-profile', arguments: userId);
  }
}

// Version GetX de la page (optionnelle)
class MonComptePageGetX extends StatelessWidget {
  final int? userId;

  const MonComptePageGetX({Key? key, this.userId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MonCompteController(userId: userId));

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text('MON COMPTE'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.refreshData,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Colors.black,));
        }

        if (controller.userData.value == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text('Aucune donnée disponible'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: controller.refreshData,
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
        }

        final user = controller.userData.value!;
        final dateNaissance = user.date != null
            ? DateFormat('dd/MM/yyyy').format(user.date!)
            : 'Non renseignée';

        return RefreshIndicator(
          onRefresh: controller.fetchUserData,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.blue.shade100,
                      child: const Icon(Icons.person, size: 60, color: Colors.blue),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.nom,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Bon retour !',
                      style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: Colors.grey),
                    ),
                    const SizedBox(height: 30),
                    // ... Autres champs utilisateur
                    ElevatedButton(
                      onPressed: controller.goToModifierProfile,
                      child: const Text('Modifier le profil'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}