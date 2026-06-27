import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:first/GLoginPage1.dart';
import 'package:flutter/material.dart';

class ChPassController extends GetxController {
  var name = ''.obs;
  var password = ''.obs;
  var cpassword = ''.obs;
  var telephone = ''.obs;
  var email = ''.obs;
  var msg = ''.obs;


  void changePassword() async {
    if (name.value.isEmpty ||
        password.value.isEmpty ||
        cpassword.value.isEmpty ||
        telephone.value.isEmpty ||
        email.value.isEmpty) {
      msg.value = "Veuillez remplir tous les champs";
      return;
    }

    if (password.value != cpassword.value) {
      msg.value = "Mots de passe différents";
      return;
    }

    int telephoneInt = int.tryParse(telephone.value) ?? 0;
    if (telephoneInt == 0) {
      msg.value = "Veuillez entrer un numéro de téléphone valide.";
      return;
    }

    // Préparer les données
    final data = {
      'nom': name.value,
      'mot_de_pass': password.value,
      'mot_de_passC': cpassword.value,
      'email': email.value,
      'telephone': telephoneInt,
    };

    try {


      final response = await http.post(
        Uri.parse('https://louly.pythonanywhere.com/chMot'),
          headers: {
            'Content-Type': 'application/json',
          },
        body: jsonEncode(data),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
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
        Get.off(() => LoginPaget());
      } else {
        msg.value = "Informations incorrectes (${response.statusCode})";
      }
    } catch (e) {
      msg.value = "Erreur de connexion au serveur: $e";
    }
  }
}



