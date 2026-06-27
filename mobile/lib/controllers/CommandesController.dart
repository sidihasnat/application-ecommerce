import 'package:first/GLoginPage1.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:get/get.dart';

class CommandesController extends GetxController {
  final RxList<dynamic> commandes = <dynamic>[].obs;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> fetchCommandes(int userId) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final box = GetStorage();
      final token = box.read('token');

      final response = await http.get(
        Uri.parse(
          "https://louly.pythonanywhere.com/commandes_utilisateur/$userId",
        ),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
      );

      handleAuthStatus(response.statusCode);


      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          commandes.value = data;
        } else {
          throw Exception("Format de données invalide");
        }
      } else {
        throw Exception("Erreur serveur: ${response.statusCode}");
      }
    } catch (e) {
      errorMessage.value = "Erreur: ${e.toString()}";
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateStatut(int commandeId, int userId) async {

    final box = GetStorage();
    final token = box.read('token');

    final response = await http.put(
      Uri.parse("https://louly.pythonanywhere.com/modifier_statut_commande/$commandeId"),
      headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    );
    handleAuthStatus(response.statusCode);


    if (response.statusCode == 200) {
      Get.snackbar(
        'Succès',
        'Recu avec succès',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        borderRadius: 10,
        margin: EdgeInsets.all(15),
        duration: Duration(seconds: 3),
        isDismissible: true,
        forwardAnimationCurve: Curves.easeOutBack,
      );
      fetchCommandes(userId);
    }
  }

  double parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  Color getStatusColor(dynamic status) {
    final statusStr = status?.toString().toLowerCase() ?? '';
    switch (statusStr) {
      case 'payé':
        return Colors.black;
      case 'reçu':
        return Colors.green;
      case 'annulée':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}


