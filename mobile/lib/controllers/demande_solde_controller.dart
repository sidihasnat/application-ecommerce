import 'package:first/GLoginPage1.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';


class DemandeSoldeController extends GetxController {
  var solde = ''.obs;
  var numeroT = ''.obs;
  var plateformeChoisie = RxnString();

  List<String> plateformes = ["Bankily", "Sedad", "Masrvi"];

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> envoyerDemande(int userId) async {
    if (solde.value.isEmpty || numeroT.value.isEmpty || plateformeChoisie.value == null) {
      Get.snackbar("Erreur", "Veuillez remplir tous les champs",
          backgroundColor: Get.theme.colorScheme.error,
          colorText: Get.theme.colorScheme.onError);
      return;
    }

    final data = {
      'id_utilisateur': userId,
      'montant': int.parse(solde.value),
      'platforme': plateformeChoisie.value,
      'numero': numeroT.value
    };

    final box = GetStorage();
    final token = box.read('token');

    final response = await http.post(
      Uri.parse("https://louly.pythonanywhere.com/retrait_demande"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
    );
    handleAuthStatus(response.statusCode);
    if (response.statusCode == 200) {
      Get.back();
      Get.snackbar(
        'Succès',
        "Demande envoyée avec succès",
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
      final responseData = jsonDecode(response.body);
      final error = responseData['error'] ?? "Erreur inconnue";
      Get.snackbar("Erreur", error, backgroundColor: Colors.red, colorText: Colors.white);
    }
  }
}

