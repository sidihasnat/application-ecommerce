import 'package:first/GLoginPage1.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:first/controllers/HomeController.dart';
import 'package:first/models/Models.dart';


class FavoriteController extends GetxController {
  final RxList<Produit> favoriteProduits = <Produit>[].obs;
  final int userId;

  FavoriteController({required this.userId});

  @override
  void onInit() {
    super.onInit();
    fetchFavoriteProduits();
  }

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> fetchFavoriteProduits() async {
    try {

      final box = GetStorage();
      final token = box.read('token');

      final response = await http.get(
        Uri.parse('https://louly.pythonanywhere.com/favorite/$userId'),

          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
      );
      handleAuthStatus(response.statusCode);

      print("Status CodeSuiii: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        favoriteProduits.value = data.map((e) => Produit.fromJson(e)).toList();
      } else {
        print("Erreur recent: ${response.body}");
      }
    } catch (e) {
      print("Erreur lors du fetch: $e");
    }
  }

  Future<void> toggleFavorite(int idProduit) async {
    try {
      final response = await http.post(
        Uri.parse('https://louly.pythonanywhere.com/sfavori'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id': userId, 'id_produit': idProduit}),
      );

      if (response.statusCode == 200) {
        await fetchFavoriteProduits();
        Get.snackbar(
          'Succès',
          'Supprime avec succes',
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
    } catch (e) {
      print("Erreur lors de la suppression: $e");
    }
  }
}

