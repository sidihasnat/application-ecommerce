import 'dart:convert';
import 'dart:io';
import 'package:first/GHomeNavigationPage.dart';
import 'package:first/GLoginPage1.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class AjouterProduitController extends GetxController {
  final int userId;

  AjouterProduitController(this.userId);

  final nomController = TextEditingController();
  final prixController = TextEditingController();
  final tailleChauController = TextEditingController();

  RxnString selectedCategorie = RxnString();
  RxnString selectedAge = RxnString();
  RxnString selectedGenre = RxnString();
  RxnString selectedCouleur = RxnString();
  RxnString selectedTaille = RxnString();

  RxList<File?> images = RxList<File?>.filled(4, null);
  final picker = ImagePicker();

  final List<String> categorie = [
    'chemises', 'pantalon', 'chaussures', 'accessoires', 'melhfa', 'boubou', 'autre',
  ];
  final List<String> genre = ["Homme", "Femme"];
  final List<String> age = ["Adulte", "Enfant", "Adolescents"];
  final List<String> taille = ['XS', 'S', 'M', 'L', 'Xl', 'XXL'];
  final List<String> couleur = [
    'noir', 'blanc', 'gris', 'bleu', 'rouge', 'vert', 'jaune', 'marron', 'rose',
    'violet', 'orange', 'marine', 'beige',
  ];

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> choisirImage(int index) async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      images[index] = File(picked.path);
      images.refresh();
    }
  }

  Future<void> envoyerProduit() async {
    if (images[0] == null) {
      Get.snackbar(
        'Erreur',
        "Vous devez sélectionner l'image principale",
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

    if (nomController.text.isEmpty ||
        prixController.text.isEmpty ||
        selectedCategorie.value == null ||
        selectedAge.value == null ||
        selectedCouleur.value == null ||
        (selectedCategorie.value == "chaussures"
            ? tailleChauController.text.isEmpty
            : selectedTaille.value == null) ||
        selectedGenre.value == null) {
      Get.snackbar(
        'Erreur',
        "Veuillez remplir tous les champs",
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

    List<Map<String, dynamic>> imagesBase64 = [];
    for (int i = 0; i < images.length; i++) {
      if (images[i] != null) {
        final bytes = await images[i]!.readAsBytes();
        imagesBase64.add({
          'image': base64Encode(bytes),
          'principale': i == 0,
        });
      }
    }

    Map<String, dynamic> data = {
      'nom': nomController.text,
      'prix': prixController.text,
      'catalogue': selectedCategorie.value,
      'id_vendeur': userId,
      'age': selectedAge.value,
      'couleur': selectedCouleur.value,
      'taille': selectedCategorie.value == "chaussures"
          ? tailleChauController.text
          : selectedTaille.value,
      'genre': selectedGenre.value,
      'images': imagesBase64,
    };

    final box = GetStorage();
    final token = box.read('token');
    void handleAuthStatus(int statusCode) {
      if (statusCode == 401) {
        final box = GetStorage();
        box.remove('token');
        Get.offAll(() => LoginPaget());
      }
    }

    final response = await http.post(
      Uri.parse("https://louly.pythonanywhere.com/ajouter_produit"),
        headers: {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
    },
      body: jsonEncode(data),
    );
    handleAuthStatus(response.statusCode);


    if (response.statusCode == 200) {
      Get.snackbar(
        'Succès',
        "Produit ajouté avec succès",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        borderRadius: 10,
        margin: EdgeInsets.all(15),
        duration: Duration(seconds: 3),
        isDismissible: true,
        forwardAnimationCurve: Curves.easeOutBack,
      );
      reset();
      Get.offAll(() => HomeNavigationPage(userId: userId));
    } else {
      Get.snackbar(
        'Erreur',
        "Erreur lors de l'envoi: ${response.body}",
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
  void reset() {
    nomController.clear();
    prixController.clear();
    tailleChauController.clear();

    selectedCategorie.value = null;
    selectedAge.value = null;
    selectedGenre.value = null;
    selectedCouleur.value = null;
    selectedTaille.value = null;

    for (int i = 0; i < images.length; i++) {
      images[i] = null;
    }
    images.refresh();
  }


  @override
  void onClose() {
    nomController.dispose();
    prixController.dispose();
    tailleChauController.dispose();
    super.onClose();
  }
}


