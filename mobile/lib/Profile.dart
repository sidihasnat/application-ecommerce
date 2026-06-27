import 'package:first/Apropos.dart';
import 'package:first/GChangerMotDePass.dart';
import 'package:first/GLoginPage1.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'moncompte.dart';
import 'modifierProfile.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class UserLoaderController extends GetxController {
  final Rxn<int> userId = Rxn<int>();
  final Rxn<Map<String, dynamic>> userData = Rxn<Map<String, dynamic>>();
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserId();
  }

  Future<void> fetchUserId() async {
    try {
      isLoading.value = true;
      final response = await http.get(
        Uri.parse('https://louly.pythonanywhere.com/utilisateur/35'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        userId.value = data['id'];

        // Navigation automatique vers la page de profil avec Get.to()
        Get.off(() => ProfilePage(), arguments: userId.value);
      } else {
        _showError("Erreur lors de la récupération de l'ID utilisateur");
      }
    } catch (e) {
      _showError('Erreur de connexion: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchUserDataAuto(int userId) async {
    try {
      final response = await http.post(
        Uri.parse('https://louly.pythonanywhere.com/utilisateur/35'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id': userId}),
      );

      if (response.statusCode == 200) {
        userData.value = json.decode(response.body);
      } else {
        _showError('Erreur : ${response.body}');
      }
    } catch (e) {
      _showError('Erreur lors de la récupération des données: ${e.toString()}');
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Erreur',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.error,
      colorText: Get.theme.colorScheme.onError,
    );
  }
}

class ProfileController extends GetxController {
  late int userId;
  final Rxn<Map<String, dynamic>> userData = Rxn<Map<String, dynamic>>();
  final RxBool isLoading = true.obs;

  ProfileController({int? userId}) {
    if (userId != null) {
      this.userId = userId;
    }
  }

  @override
  void onInit() {
    super.onInit();
    if (!hasUserId()) {
      userId = Get.arguments ?? 35;
    }
    fetchUserData();
  }

  bool hasUserId() {
    try {
      return userId != null;
    } catch (e) {
      return false;
    }
  }

  Future<void> fetchUserData() async {
    try {
      isLoading.value = true;
      final response = await http.get(
        Uri.parse('https://louly.pythonanywhere.com/utilisateur/$userId'),
      );

      if (response.statusCode == 200) {
        userData.value = json.decode(response.body);
      } else {
        _showError('Erreur lors de la récupération des données utilisateur');
      }
    } catch (e) {
      _showError('Erreur de connexion: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  void refreshUserData() {
    fetchUserData();
  }

  void goToMonCompte() {
    Get.to(() => MonComptePage(), arguments:  userId);
  }

  void goToModifierProfile() {
    Get.to(() => ModifierProfilePage(), arguments: userId);
  }

  void goToChangePassword() {
    Get.to(() => chPass2(userId: userId));
  }

  void goToAbout() {
    Get.to(() => AboutPage());
  }

  void showPosition() {
    final data = userData.value;
      if (data!= null && data['longitude']!= null && data['latitude']!= null && data['longitude']!=0 && data['latitude']!=0) {
        Get.to(() => CarteVendeurPage(
          latitude: data['latitude'],
          longitude: data['longitude'],
          nomVendeur: "Vendeur de ${data['nom']}",
        ));
      } else {
        Get.snackbar(
          'Information',
          'Localisation du vendeur non disponible.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          borderRadius: 10,
          margin: const EdgeInsets.all(15),
          duration: const Duration(seconds: 3),
          isDismissible: true,
          forwardAnimationCurve: Curves.easeOutBack,
        );
      }
  }

  void logout() {
    Get.dialog(
      AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Get.offAll(() => LoginPaget()),
            child: const Text('Déconnexion', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    Get.snackbar(
      'Erreur',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.error,
      colorText: Get.theme.colorScheme.onError,
    );
  }
}

// bindings.dart
class UserLoaderBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UserLoaderController>(() => UserLoaderController());
  }
}

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    final userId = Get.arguments as int? ?? 35;
    Get.lazyPut<ProfileController>(() => ProfileController(userId: userId));
  }
}

class UserLoaderPage extends GetView<UserLoaderController> {
  const UserLoaderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Obx(() => controller.isLoading.value
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 20),
            Text(
              'Chargement...',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
      )
          : const Center(
        child: Text(
          'Redirection...',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      )),
    );
  }
}

// profile_page.dart
class ProfilePage extends StatelessWidget {
  final int? userId;

  const ProfilePage({super.key, this.userId});

  @override
  Widget build(BuildContext context) {
    late ProfileController controller;

    try {
      controller = Get.find<ProfileController>();
    } catch (e) {
      controller = Get.put(ProfileController(userId: userId));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Colors.black,));
        }

        if (controller.userData.value == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('Aucune donnée disponible'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: controller.refreshUserData,
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
        }

        final user = controller.userData.value!;

        return RefreshIndicator(
          onRefresh: controller.fetchUserData,
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildProfileHeader(user, controller),
              const SizedBox(height: 30),
              const Divider(),
              const SizedBox(height: 10),
              _buildProfileOptions(controller),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildProfileHeader(Map<String, dynamic> user, ProfileController controller) {
    return Center(
      child: Column(
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: CircleAvatar(
              backgroundColor: Colors.grey.shade300,
              child: const Icon(Icons.person, size: 60, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user['nom'] ?? 'Nom non disponible',
            style: const TextStyle(
              color: Colors.black,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Tél: ${user['telephone'] ?? 'Non disponible'}",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
          Text(
            "Email: ${user['email'] ?? 'Non disponible'}",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 200,
            child: ElevatedButton(
              onPressed: controller.goToMonCompte,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: const StadiumBorder(),
              ),
              child: const Text(
                "Mon compte",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileOptions(ProfileController controller) {
    return Column(
      children: [
        ProfileOptionTile(
          title: "La position",
          icon: Icons.location_on,
          onPress: controller.showPosition,
        ),
        ProfileOptionTile(
          title: "Modifier le profil",
          icon: Icons.edit,
          onPress: controller.goToModifierProfile,
        ),
        ProfileOptionTile(
          title: "Modifier le mot de passe",
          icon: Icons.password,
          onPress: controller.goToChangePassword,
        ),
        const Divider(color: Colors.grey),
        const SizedBox(height: 10),
        ProfileOptionTile(
          title: "À propos de nous",
          icon: Icons.info,
          onPress: controller.goToAbout,
        ),
        ProfileOptionTile(
          title: "Déconnexion",
          icon: Icons.logout,
          textColor: Colors.red,
          endIcon: false,
          onPress: controller.logout,
        ),
      ],
    );
  }
}

class ProfileOptionTile extends StatelessWidget {
  const ProfileOptionTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onPress,
    this.endIcon = true,
    this.textColor,
  });

  final String title;
  final IconData icon;
  final VoidCallback onPress;
  final bool endIcon;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: onPress,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.black,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
          child: Icon(icon, color: Colors.black),
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: textColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: endIcon
            ? Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey.withOpacity(0.1),
          ),
          child: const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: Colors.grey,
          ),
        )
            : null,
      ),
    );
  }
}

class CarteVendeurPage extends StatelessWidget {
  final double latitude;
  final double longitude;
  final String nomVendeur;

  const CarteVendeurPage({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.nomVendeur,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Localisation du vendeur"),
        centerTitle: true,
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(latitude, longitude),
          initialZoom: 15.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.app',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: LatLng(latitude, longitude),
                width: 60,
                height: 60,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Text(
                        nomVendeur,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 30,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nomVendeur,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.grey, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          "Lat: ${latitude.toStringAsFixed(4)}, Lng: ${longitude.toStringAsFixed(4)}",
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}