import 'dart:convert';
import 'package:first/GLoginPage1.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class PanierController extends GetxController {
  final int userId;

  PanierController({required this.userId});

  final RxList<dynamic> produits = <dynamic>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPanier();
  }

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }


  Future<void> fetchPanier() async {
    isLoading.value = true;
    try {
      final box = GetStorage();
      final token = box.read('token');

      final response = await http.get(Uri.parse('https://louly.pythonanywhere.com/panier/$userId'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
      );
      handleAuthStatus(response.statusCode);

      if (response.statusCode == 200) {
        produits.value = jsonDecode(response.body);
        print(produits);
      } else {
        throw Exception("Erreur serveur");
      }
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Erreur lors du chargement du panier : $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> modifierQuantite(int idProduit, int nouvelleQuantite) async {
    try {
      final box = GetStorage();
      final token = box.read('token');
      final response = await http.put(
        Uri.parse("https://louly.pythonanywhere.com/modifier_quantite"),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        body: jsonEncode({
          "id_utilisateur": userId,
          "id_produit": idProduit,
          "quantite": nouvelleQuantite,
        }),
      );
      handleAuthStatus(response.statusCode);

      fetchPanier();
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Erreur de modification : $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> supprimerProduit(int idProduit) async {
    try {
      final box = GetStorage();
      final token = box.read('token');
      final response = await http.delete(Uri.parse("https://louly.pythonanywhere.com/panier/$userId/$idProduit"),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
      );
      handleAuthStatus(response.statusCode);

      fetchPanier();
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Erreur de suppression : $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> commander() async {
    try {
      final box = GetStorage();
      final token = box.read('token');
      final response = await http.post(
        Uri.parse("https://louly.pythonanywhere.com/commander"),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        body: jsonEncode({"id_utilisateur": userId}),
      );
      handleAuthStatus(response.statusCode);

      if (response.statusCode == 200) {
        Get.snackbar(
          "Succès",
          "Commande réussie !",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        fetchPanier();
      } else {
        final err = jsonDecode(response.body);
        Get.snackbar(
          "Erreur",
          err['error'] ?? "Erreur",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Erreur lors de la commande : $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  double get total {
    return produits.fold(0.0, (sum, p) {
      double prix = double.tryParse(p['prix_final'].toString()) ?? 0.0;
      int quantite = int.tryParse(p['quantite'].toString()) ?? 0;
      return sum + prix * quantite;
    });
  }
}
