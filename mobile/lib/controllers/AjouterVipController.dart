import 'package:first/GLoginPage1.dart';
import 'package:first/GVip.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';


class AjouterVipControlle extends GetxController {
  final int userId;

  AjouterVipControlle(this.userId);

  var selectedNiveau = RxnInt();
  var selectedDuree = RxnInt();
  var msg = RxnString("");

  int getPrix(int niveau, int duree) {
    int tarifParMois = {
      1: 300,
      2: 400,
      3: 500,
    }[niveau] ?? 0;

    return tarifParMois * duree;
  }

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> vip() async {
    if (selectedDuree.value == null || selectedNiveau.value == null) {
      msg.value = "Veuillez remplir tous les champs";
      return;
    }

    int prix = getPrix(selectedNiveau.value!, selectedDuree.value!);

    final abonnement = {
      "id": userId,
      "niveau": selectedNiveau.value,
      "duree": selectedDuree.value,
      "prix": prix,
    };
    print(abonnement);

    try {

      final box = GetStorage();
      final token = box.read('token');

      var response = await http.post(
        Uri.parse("https://louly.pythonanywhere.com/vip"),
          headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
      },
        body: jsonEncode(abonnement),
      );
    handleAuthStatus(response.statusCode);


    if (response.statusCode == 200 || response.statusCode == 201) {
        msg.value = "";
        Get.snackbar(
          'Succès',
          'Abonnement VIP effectué avec succès',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          borderRadius: 10,
          margin: EdgeInsets.all(15),
          duration: Duration(seconds: 3),
        );
        Get.to(() => Vip(userId: userId));
      }
      else if (response.statusCode == 400) {
        final resData = jsonDecode(response.body);
        msg.value = resData['error'] ?? "Erreur : solde insuffisant";
        Get.snackbar(
          'Erreur',
          "Solde insuffisant",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          borderRadius: 10,
          margin: EdgeInsets.all(15),
          duration: Duration(seconds: 3),
        );
      }
      else {
        msg.value = "Erreur lors de l'abonnement: ${response.statusCode}";
      }

    } catch (e) {
      msg.value = "Erreur de connexion au serveur: $e";
    }
  }

}


