import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:first/GLoginPage1.dart';
import 'package:flutter/material.dart';

class ChPassController2 extends GetxController {
  var oldpass = ''.obs;
  var password = ''.obs;
  var cpassword = ''.obs;

  var msg = ''.obs;

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  void changePassword(int userID) async {
    if (oldpass.value.isEmpty ||
        password.value.isEmpty ||
        cpassword.value.isEmpty) {
      msg.value = "Veuillez remplir tous les champs";
      return;
    }

    if (password.value != cpassword.value) {
      Get.snackbar(
        'Erreur',
        'Mots de passe différents',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        borderRadius: 10,
        margin: EdgeInsets.all(15),
        duration: Duration(seconds: 3),
        isDismissible: true,
        forwardAnimationCurve: Curves.easeOutBack,
      );
      return;
    }

    final data = {
      'id':userID,
      'oldpass': oldpass.value,
      'mot_de_pass': password.value,
      'mot_de_passC': cpassword.value,
    };

    try {

      final box = GetStorage();
      final token = box.read('token');

      final response = await http.post(
        Uri.parse('https://louly.pythonanywhere.com/chMot2'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(data),
      );

      handleAuthStatus(response.statusCode);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.back();
        Get.snackbar(
          'Succès',
          'Mot de passe modifié avec succès',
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
          'Erreur',
          'Informations incorrectes',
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
        'Erreur',
        'Erreur de connexion au serveur',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        borderRadius: 10,
        margin: EdgeInsets.all(15),
        duration: Duration(seconds: 3),
        isDismissible: true,
        forwardAnimationCurve: Curves.easeOutBack,
      );
      //msg.value = "Erreur de connexion au serveur: $e";
    }
  }
}


