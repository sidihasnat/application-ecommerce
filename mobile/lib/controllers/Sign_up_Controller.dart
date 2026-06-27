import 'dart:convert';
import 'package:first/GLoginPage1.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class SignUpController extends GetxController{

  var msg = "".obs;
  var name = ''.obs;
  var password = ''.obs;
  var passwordC = ''.obs;
  var telephone = ''.obs;
  var email = ''.obs;
  var nomBoutique = ''.obs;
  var adresse = ''.obs;
  var latitude = 0.0.obs;
  var longitude = 0.0.obs;

  void setPosition(double lat, double lng) {
    latitude.value = lat;
    longitude.value = lng;
  }

  void signUp() async {
    if (name.value.isEmpty ||
        password.value.isEmpty ||
        telephone.value.isEmpty ||
        email.value.isEmpty ||
        nomBoutique.value.isEmpty ||
        adresse.value.isEmpty ||
        latitude.value==0 || longitude.value==0) {
        msg.value = "Veuillez remplir tous les champs";
      return;
    }
    if( password.value != passwordC.value){
    msg.value = "Les mots de passe ne correspondent pas";
    return;
    }
    int telephoneInt = int.tryParse(telephone.value) ?? 0;
    if (telephoneInt == 0) {

        msg.value = "Veuillez entrer un numéro de téléphone valide.";
      return;
    }
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    if (!emailRegex.hasMatch(email.value)) {
      msg.value = "Veuillez entrer une adresse email valide.";
      return;
    }

    Map<String, dynamic> userData = {
      "nom": name.value,
      "email": email.value,
      "mot_de_pass": password.value,
      "telephone": telephoneInt,
      "nomBoutique": nomBoutique.value,
      "adresseBoutique": adresse.value,
      "latitude": latitude.value,
      "longitude": longitude.value,

    };
    try {
      var response = await http.post(
        Uri.parse("https://louly.pythonanywhere.com/auth/signup"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(userData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.to(() => LoginPaget());
        Get.snackbar(
          'Succès',
          'enregistre avec success',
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
          msg.value = "Erreur lors de l'inscription: ${response.statusCode}";
      }
    } catch (e) {

        msg.value = "Erreur de connexion au serveur: $e";
    }
  }


}
