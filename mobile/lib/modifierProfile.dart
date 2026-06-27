import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class ModifierProfileController extends GetxController {
  final TextEditingController nomController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController telephoneController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  final selectedDate = DateTime.now().obs;
  final isLoading = false.obs;

  // Variables pour la position
  final latitude = 0.0.obs;
  final longitude = 0.0.obs;

  late int userId;

  ModifierProfileController({int? userId}) {
    this.userId = userId ?? 35;
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is int) {
      userId = Get.arguments;
    }
    loadUserData();
  }

  Future<void> loadUserData() async {
    isLoading.value = true;
    try {
      final response = await http.get(
        Uri.parse('https://louly.pythonanywhere.com/utilisateur/$userId'),
      );

      if (response.statusCode == 200) {
        final userData = json.decode(response.body);

        nomController.text = userData['nom'] ?? '';
        emailController.text = userData['email'] ?? '';
        telephoneController.text = userData['telephone'] ?? '';

        // Charger la position si elle existe
        if (userData['latitude'] != null && userData['longitude'] != null) {
          try {
            latitude.value = double.parse(userData['latitude'].toString());
            longitude.value = double.parse(userData['longitude'].toString());
            print('Position utilisateur chargée: ${latitude.value}, ${longitude.value}');
          } catch (e) {
            print('Erreur parsing position: $e');
            _setDefaultPosition();
          }
        } else {
          print('Aucune position trouvée en base, utilisation position par défaut');
          _setDefaultPosition();
        }

        if (userData['date_naissance'] != null) {
          try {
            DateTime parsedDate;
            String dateString = userData['date_naissance'].toString();

            if (dateString.contains('-')) {
              parsedDate = DateTime.parse(dateString);
            } else {
              parsedDate = HttpDate.parse(dateString);
            }

            selectedDate.value = parsedDate;
            dateController.text = DateFormat('dd/MM/yyyy').format(selectedDate.value);
          } catch (e) {
            print('Erreur parsing date: $e');
            dateController.text = DateFormat('dd/MM/yyyy').format(selectedDate.value);
          }
        } else {
          dateController.text = DateFormat('dd/MM/yyyy').format(selectedDate.value);
        }
      }
    } catch (e) {
      print('Erreur lors du chargement des données: $e');
      _showError('Erreur lors du chargement des données utilisateur');
      _setDefaultPosition(); // Position par défaut en cas d'erreur
    } finally {
      isLoading.value = false;
    }
  }

  void _setDefaultPosition() {
    // Position par défaut à Nouakchott
    latitude.value = 18.079;
    longitude.value = -15.965;
    print('Position par défaut définie: ${latitude.value}, ${longitude.value}');
  }

  void setPosition(double lat, double lng) {
    latitude.value = lat;
    longitude.value = lng;
    print('Position mise à jour: $lat, $lng');
  }

  void ouvrirCarteSelection() async {
    final result = await Get.to(() => MapPickerPage());
  }

  Future<bool> modifierProfil({
    required int id,
    required String nom,
    required String email,
    required String dateNaissance,
    String? telephone,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final url = Uri.parse('https://louly.pythonanywhere.com/utilisateur/$id');

      final bodyData = {
        'id': id,
        'nom': nom,
        'email': email,
        'date_naissance': dateNaissance,
      };

      if (telephone != null && telephone.isNotEmpty) {
        bodyData['telephone'] = telephone;
      }

      if (latitude != null && longitude != null) {
        bodyData['latitude'] = latitude.toString();
        bodyData['longitude'] = longitude.toString();
      }

      final jsonBody = jsonEncode(bodyData);

      print('=== DÉBUT DE LA REQUÊTE PUT ===');
      print('URL: $url');
      print('Headers: {"Content-Type": "application/json"}');
      print('Body: $jsonBody');
      print('================================');

      final response = await http.put(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonBody,
      );

      print('=== RÉPONSE DU SERVEUR ===');
      print('Status Code: ${response.statusCode}');
      print('Headers: ${response.headers}');
      print('Body: ${response.body}');
      print('==========================');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Requête réussie');
        return true;
      } else {
        print('❌ Erreur HTTP: ${response.statusCode}');
        print('Corps de la réponse: ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Exception lors de la requête: $e');
      return false;
    }
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != selectedDate.value) {
      selectedDate.value = picked;
      dateController.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  Future<void> sauvegarderProfil() async {
    if (nomController.text.trim().isEmpty) {
      _showError('Le nom est requis');
      return;
    }

    if (emailController.text.trim().isEmpty || !GetUtils.isEmail(emailController.text.trim())) {
      _showError('Email valide requis');
      return;
    }

    isLoading.value = true;

    try {
      print('=== DÉBUT SAUVEGARDE ===');
      print('UserID: $userId');
      print('Nom: ${nomController.text.trim()}');
      print('Email: ${emailController.text.trim()}');
      print('Téléphone: ${telephoneController.text.trim()}');
      print('Date: ${selectedDate.value}');
      print('Position: ${latitude.value}, ${longitude.value}');
      print('========================');

      final success = await modifierProfil(
        id: userId,
        nom: nomController.text.trim(),
        email: emailController.text.trim(),
        telephone: telephoneController.text.trim(),
        dateNaissance: "${selectedDate.value.year}-${selectedDate.value.month.toString().padLeft(2, '0')}-${selectedDate.value.day.toString().padLeft(2, '0')}",
        latitude: latitude.value != 0.0 ? latitude.value : null,
        longitude: longitude.value != 0.0 ? longitude.value : null,
      );

      print('Résultat de modifierProfil: $success');

      if (success) {
        _showSuccess('Profil mis à jour avec succès');
        await Future.delayed(const Duration(seconds: 2));
        Get.back(result: true);
      } else {
        _showError('Erreur lors de la mise à jour du profil');
      }
    } catch (e) {
      print('Exception dans sauvegarderProfil: $e');
      _showError('Erreur de connexion: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'Succès',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  void _showError(String message) {
    Get.snackbar(
      'Erreur',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void onClose() {
    nomController.dispose();
    emailController.dispose();
    telephoneController.dispose();
    dateController.dispose();
    super.onClose();
  }
}

class MapPickerPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ModifierProfileController>();
    LatLng defaultCenter = LatLng(18.079, -15.965); // Nouakchott

    LatLng initialCenter = (controller.latitude.value != 0.0 && controller.longitude.value != 0.0)
        ? LatLng(controller.latitude.value, controller.longitude.value)
        : defaultCenter;

    return Scaffold(
      appBar: AppBar(
        title: Text("Choisir l'emplacement"),
        actions: [
          IconButton(
            icon: Icon(Icons.check, color: Colors.green),
            onPressed: () => Get.back(),
          ),
        ],
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: initialCenter,
          initialZoom: 13.0,
          onTap: (tapPosition, point) {
            controller.setPosition(point.latitude, point.longitude);
          },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.app',
          ),
          Obx(() {
            if (controller.latitude.value == 0.0 &&
                controller.longitude.value == 0.0) {
              return MarkerLayer(markers: []);
            }
            return MarkerLayer(
              markers: [
                Marker(
                  point: LatLng(controller.latitude.value, controller.longitude.value),
                  width: 40,
                  height: 40,
                  child: Icon(Icons.location_on, color: Colors.red, size: 40),
                ),
              ],
            );
          }),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(16),
        child: Obx(() => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (controller.latitude.value != 0.0 && controller.longitude.value != 0.0)
              Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.red),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Lat: ${controller.latitude.value.toStringAsFixed(6)}\nLng: ${controller.longitude.value.toStringAsFixed(6)}',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    child: Text("Annuler"),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: Text("Confirmer"),
                  ),
                ),
              ],
            ),
          ],
        )),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.back(),
        backgroundColor: Colors.green,
        child: Icon(Icons.check, color: Colors.white),
      ),
    );
  }
}

// Page ModifierProfilePage sans le champ mot de passe
class ModifierProfilePage extends StatelessWidget {
  final int? userId;
  const ModifierProfilePage({super.key, this.userId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ModifierProfileController(userId: userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text("MODIFIER LE PROFIL",),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.nomController.text.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Colors.black,));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Nom:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller.nomController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.person),
                  hintText: "Entrez votre nom",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                "Email:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller.emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.email),
                  hintText: "Entrez votre email",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                "Téléphone:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller.telephoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.phone),
                  hintText: "Entrez votre téléphone",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                "Date de naissance:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => controller.selectDate(context),
                child: AbsorbPointer(
                  child: TextField(
                    controller: controller.dateController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                      hintText: "Sélectionnez une date",
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Section Position
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Position:",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  ElevatedButton.icon(
                    onPressed: controller.ouvrirCarteSelection,
                    icon: const Icon(Icons.map, size: 18,color:Colors.black),
                    label: const Text("Choisir position"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      side: BorderSide(color: Colors.black, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Obx(() => Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.red, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: (controller.latitude.value != 0.0 && controller.longitude.value != 0.0)
                          ? Text(
                        'Lat: ${controller.latitude.value.toStringAsFixed(6)}\n'
                            'Lng: ${controller.longitude.value.toStringAsFixed(6)}',
                        style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                      )
                          : const Text(
                        'Aucune position sélectionnée',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: Obx(() => ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : controller.sauvegarderProfil,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: controller.isLoading.value
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : const Text(
                    'Sauvegarder les modifications',
                    style: TextStyle(fontSize: 16),
                  ),
                )),
              ),
            ],
          ),
        );
      }),
    );
  }
}