import 'dart:convert';
import 'package:first/GLoginPage1.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:io';
import 'package:first/models/Models.dart';
import '../local_db.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class HomeController extends GetxController {
  final int userId;
  HomeController(this.userId);

  final recentProduits = <Produit>[].obs;
  final topProduits = <Produit>[].obs;
  final isLoading = false.obs;
  final error = ''.obs;
  final isConnected = false.obs;

  final categories = [
    {"nom": "Tous", "image": "images/all.png"},
    {"nom": "Chemises", "image": "images/chemise.jpg"},
    {"nom": "Pantalon", "image": "images/pantalon.png"},
    {"nom": "Chaussures", "image": "images/Chaussures.jpg"},
    {"nom": "Accessoires", "image": "images/accessoir.jpg"},
    {"nom": "Melhfa", "image": "images/accessoir.jpg"},
    {"nom": "Boubou", "image": "images/accessoir.jpg"},
  ];

  @override
  void onInit() async {
    super.onInit();
    await LocalDB.initDB();
    await checkConnectivityAndLoadData();
  }

  Future<bool> _canReachServer() async {
    try {
      var connectivity = await Connectivity().checkConnectivity();
      if (connectivity == ConnectivityResult.none) {
        return false;
      }

      final response = await http.get(
        Uri.parse('https://louly.pythonanywhere.com/api/test'),
        headers: {
          'Connection': 'close',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 3));

      return response.statusCode == 200;
    } catch (e) {
      print('Erreur de connectivité: $e');
      return false;
    }
  }

  Future<void> checkConnectivityAndLoadData() async {
    isConnected.value = await _canReachServer();
    await fetchRecentProduits();
    await fetchTopProduits();
  }

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> fetchRecentProduits() async {
    try {
      isLoading(true);
      error('');

      if (isConnected.value) {
        final box = GetStorage();
        final token = box.read('token');

        final response = await http.get(
          Uri.parse('https://louly.pythonanywhere.com/recent/$userId'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );

        handleAuthStatus(response.statusCode);

        if (response.statusCode == 200) {
          final List data = jsonDecode(response.body);
          final produits = data.map((e) => Produit.fromJson(e)).toList();

          recentProduits.assignAll(produits);

          return;
        } else {
          throw Exception('Failed to load recent products from API');
        }
      }

      final produits = await LocalDB.getRecentProduits();
      recentProduits.assignAll(produits);

      if (produits.isEmpty && !isConnected.value) {
        error('Aucun produit récent trouvé en mode hors ligne');
      }

    } catch (e) {
      error(e.toString());
      print("Erreur recent: $e");

      if (isConnected.value) {
        try {
          final produits = await LocalDB.getRecentProduits();
          recentProduits.assignAll(produits);
        } catch (localError) {
          print("Erreur fallback local: $localError");
        }
      }
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchTopProduits() async {
    try {
      isLoading(true);
      error('');

      if (isConnected.value) {
        final box = GetStorage();
        final token = box.read('token');

        final response = await http.get(
          Uri.parse('https://louly.pythonanywhere.com/top-rated/$userId'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );

        handleAuthStatus(response.statusCode);

        if (response.statusCode == 200) {
          final List data = jsonDecode(response.body);
          final produits = data.map((e) => Produit.fromJson(e)).toList();

          topProduits.assignAll(produits);

          return;
        } else {
          throw Exception('Failed to load top products from API');
        }
      }

      final produits = await LocalDB.getTopProduits();
      topProduits.assignAll(produits);

      if (produits.isEmpty && !isConnected.value) {
        error('Aucun produit top trouvé en mode hors ligne');
      }

    } catch (e) {
      error(e.toString());
      print("Erreur top products: $e");

      if (isConnected.value) {
        try {
          final produits = await LocalDB.getTopProduits();
          topProduits.assignAll(produits);
        } catch (localError) {
          print("Erreur fallback local: $localError");
        }
      }
    } finally {
      isLoading(false);
    }
  }

  Future<void> toggleFavorite(int idProduit) async {
    try {
      if (!isConnected.value) {
        Get.snackbar(
          'Pas de connexion',
          'Impossible d\'ajouter aux favoris sans connexion internet',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          borderRadius: 10,
          margin: EdgeInsets.all(15),
          duration: Duration(seconds: 3),
          isDismissible: true,
          forwardAnimationCurve: Curves.easeOutBack,
        );
        return;
      }

      final box = GetStorage();
      final token = box.read('token');

      final response = await http.post(
        Uri.parse('https://louly.pythonanywhere.com/favori'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'id': userId, 'id_produit': idProduit}),
      );

      handleAuthStatus(response.statusCode);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['message'] == "Deja enregistré") {
          Get.snackbar(
            'Information',
            'Ce produit est déjà dans vos favoris.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            borderRadius: 10,
            margin: EdgeInsets.all(15),
            duration: Duration(seconds: 3),
            isDismissible: true,
            forwardAnimationCurve: Curves.easeOutBack,
          );
        } else {
          Get.snackbar(
            'Succès',
            'Ajouté avec succès aux favoris',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
            borderRadius: 10,
            margin: EdgeInsets.all(15),
            duration: Duration(seconds: 3),
            isDismissible: true,
            forwardAnimationCurve: Curves.easeOutBack,
          );
        }
      } else {
        throw Exception('Failed to toggle favorite');
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Une erreur est survenue',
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
  }

  Future<void> refreshData() async {
    await checkConnectivityAndLoadData();
  }
}

