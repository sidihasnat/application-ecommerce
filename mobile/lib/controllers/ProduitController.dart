import 'package:first/GLoginPage1.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';

class ProduitD {
  final int id;
  final String nom;
  final String image;
  final double prix;
  final double note;
  final int nb;
  final String age;
  final String genre;
  final String couleur;
  final String taille;
  final int reduction;
  final int telephoneV;
  final double? latitude;
  final double? longitude;

  ProduitD({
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
    required this.telephoneV,
    this.latitude,
    this.longitude,
  });

  factory ProduitD.fromJson(Map<String, dynamic> json) {
    return ProduitD(
      id: json['id'],
      nom: json['nom'],
      image: json['url_image'],
      prix: double.tryParse(json['prix'].toString()) ?? 0.0,
      note: double.tryParse(json['note'].toString()) ?? 0.0,
      nb: int.tryParse(json['nb'].toString()) ?? 0,
      genre: json['genre'],
      age: json['age'],
      couleur: json['couleur'],
      taille: json['taille'],
      reduction: json['reduction'],
      telephoneV: int.tryParse(json['telephone'].toString()) ?? 0,
      latitude: double.tryParse(json['latitude'].toString()) ?? 0.0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0.0,
    );
  }

  bool get hasLocation => latitude != 0 && longitude != 0;
}

class ProduitController extends GetxController {
  final int userId;
  final int produitId;

  ProduitController({required this.userId, required this.produitId});

  final Rx<ProduitD?> produit = Rx<ProduitD?>(null);
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProduitsDesc();
  }

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> fetchProduitsDesc() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final box = GetStorage();
      final token = box.read('token');

      final response = await http.get(
          Uri.parse('https://louly.pythonanywhere.com/produitDesc/$produitId'),headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      );
      handleAuthStatus(response.statusCode);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          produit.value = ProduitD.fromJson(data[0]);
        } else {
          errorMessage.value = "Produit non trouvé";
        }
      } else {
        errorMessage.value = "Erreur serveur : ${response.statusCode}";
      }
    } catch (e) {
      errorMessage.value = "Erreur : $e";
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> ajouterAuPanier() async {
    if (produit.value == null) return;

    try {
      final box = GetStorage();
      final token = box.read('token');
      final response = await http.post(
        Uri.parse("https://louly.pythonanywhere.com/ajouter_au_panier"),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
          "id_utilisateur": userId,
          "id_produit": produit.value!.id,
          "quantite": 1
        }),
      );
      handleAuthStatus(response.statusCode);

      if (response.statusCode == 200) {
        Get.back();
        Get.snackbar(
          'Succès',
          'Produit ajouté au panier',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          borderRadius: 10,
          margin: EdgeInsets.all(15),
          duration: Duration(seconds: 3),
          isDismissible: true,
          forwardAnimationCurve: Curves.easeOutBack,
        );

      } else {
        Get.snackbar(
          "Erreur",
          "Erreur lors de l'ajout au panier",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          borderRadius: 10,
          margin: EdgeInsets.all(15),
          duration: Duration(seconds: 3),
          isDismissible: true,
          forwardAnimationCurve: Curves.easeOutBack,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Erreur de connexion: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void ouvrirCarte() {
    if (produit.value?.hasLocation == true) {
      Get.to(() => CarteVendeurPage(
        latitude: produit.value!.latitude!,
        longitude: produit.value!.longitude!,
        nomVendeur: "Vendeur de ${produit.value!.nom}",
      ));
    }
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


