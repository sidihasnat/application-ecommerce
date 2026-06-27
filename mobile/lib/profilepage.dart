// mon_compte_controller.dart
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'utilisateur.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MonCompteController extends GetxController {
  final Rxn<Utilisateur> utilisateur = Rxn<Utilisateur>();
  final RxBool isLoading = true.obs;
  final RxString error = ''.obs;

  late final int userId;

  @override
  void onInit() {
    super.onInit();
    userId = Get.arguments?['userId'] ?? 35;
    fetchUtilisateur();
  }

  Future<void> fetchUtilisateur() async {
    try {
      isLoading.value = true;
      error.value = '';

      final response = await http.get(
        Uri.parse('https://louly.pythonanywhere.com/utilisateur/$userId'),
      );

      if (response.statusCode == 200) {
        utilisateur.value = Utilisateur.fromJson(jsonDecode(response.body));
      } else {
        error.value = 'Erreur serveur: ${response.statusCode}';
        _showError('Erreur lors du chargement des données');
      }
    } catch (e) {
      error.value = 'Erreur de connexion: ${e.toString()}';
      _showError('Impossible de charger les données');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshData() async {
    await fetchUtilisateur();
  }

  void goBack() {
    Get.back();
  }

  void _showError(String message) {
    Get.snackbar(
      'Erreur',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.error,
      colorText: Get.theme.colorScheme.onError,
      duration: const Duration(seconds: 3),
    );
  }

  void showSuccessMessage(String message) {
    Get.snackbar(
      'Succès',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.primary,
      colorText: Get.theme.colorScheme.onPrimary,
      duration: const Duration(seconds: 2),
    );
  }
}

class MonComptePage extends GetView<MonCompteController> {
  const MonComptePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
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
          }

          if (controller.error.value.isNotEmpty && controller.utilisateur.value == null) {
            return _buildErrorState();
          }

          if (controller.utilisateur.value == null) {
            return const Center(child: Text('Aucune donnée disponible.'));
          }

          return _buildContent();
        }),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Erreur de chargement',
              style: Get.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              controller.error.value,
              textAlign: TextAlign.center,
              style: Get.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: controller.goBack,
                  child: const Text('Retour'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: controller.refreshData,
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final user = controller.utilisateur.value!;
    final dateNaissance = user.date != null
        ? DateFormat('dd/MM/yyyy').format(user.date!)
        : 'Non renseignée';

    return RefreshIndicator(
      onRefresh: controller.refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: Container(
            width: Get.width * 0.9,
            margin: const EdgeInsets.symmetric(vertical: 20),
            padding: const EdgeInsets.all(20),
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
                _buildHeader(),
                const SizedBox(height: 20),
                _buildUserFields(user, dateNaissance),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.arrow_back),
              onPressed: controller.goBack,
            ),
            const Spacer(),
            const Text(
              'MON COMPTE',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.refresh),
              onPressed: controller.refreshData,
            ),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'Bon retour !',
          style: TextStyle(
            fontSize: 18,
            fontStyle: FontStyle.italic,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildUserFields(Utilisateur user, String dateNaissance) {
    return Column(
      children: [
        _buildUserField(Icons.person, 'Nom :', user.nom),
        _buildUserField(Icons.date_range, 'Date de naissance :', dateNaissance),
        _buildUserField(Icons.star_border, 'ID :', user.id.toString()),
        _buildUserField(Icons.email, 'Email :', user.email),
        _buildUserField(Icons.phone, 'Téléphone :', user.telephone),
        _buildPasswordField(user.motDePasse),
      ],
    );
  }

  Widget _buildUserField(IconData icon, String label, String valeur) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Get.theme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 24,
              color: Get.theme.primaryColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Text(
                    valeur,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField(String motDePasse) {
    final RxBool isPasswordVisible = false.obs;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Get.theme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.lock_outline,
              size: 24,
              color: Get.theme.primaryColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mot de passe :',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Obx(() => Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          isPasswordVisible.value
                              ? motDePasse
                              : '•' * motDePasse.length,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => isPasswordVisible.toggle(),
                        child: Icon(
                          isPasswordVisible.value
                              ? Icons.visibility_off
                              : Icons.visibility,
                          size: 20,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// mon_compte_binding.dart
class MonCompteBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MonCompteController>(() => MonCompteController());
  }
}

// Ajoutez cette route dans app_pages.dart
/*
GetPage(
  name: Routes.MON_COMPTE,
  page: () => const MonComptePage(),
  binding: MonCompteBinding(),
),
*/

// Et dans app_routes.dart (si pas déjà fait)
/*
static const MON_COMPTE = '/mon-compte';
*/