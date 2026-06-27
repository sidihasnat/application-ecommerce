import 'dart:convert';
import 'package:first/GHomeNavigationPage.dart';
import 'package:first/GHomeVendeur.dart';
import 'package:first/GLoginPage1.dart';
import 'package:first/controllers/HomeVendeurController.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:first/Gmodifier.dart';

class ModifierProduitController extends GetxController {
  final int idProduit;
  final int userId;

  ModifierProduitController(this.userId, this.idProduit);

  final TextEditingController nomController = TextEditingController();
  final TextEditingController prixController = TextEditingController();
  final TextEditingController tailleChauController = TextEditingController();

  final RxString selectedCategorie = ''.obs;
  final RxString selectedAge = ''.obs;
  final RxString selectedGenre = ''.obs;
  final RxString selectedCouleur = ''.obs;
  final RxString selectedTaille = ''.obs;

  final RxList<Map<String, dynamic>> imagesAnciennes = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> imagesNouvelles = <Map<String, dynamic>>[].obs;
  final RxList<File?> images = <File?>[].obs;
  final RxList<String> imagesASupprimer = <String>[].obs;

  final picker = ImagePicker();
  final RxBool loading = false.obs;

  final List<String> categorie = [
    'chemises',
    'pantalon',
    'chaussures',
    'accessoires',
    'melhfa',
    'boubou',
    'autre',
  ];

  final List<String> genre = ["Homme", "Femme"];
  final List<String> age = ["Adulte", "Enfant", "Adolescents"];
  final List<String> taille = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
  final List<String> couleur = [
    'noir',
    'blanc',
    'gris',
    'bleu',
    'rouge',
    'vert',
    'jaune',
    'marron',
    'rose',
    'violet',
    'orange',
    'marine',
    'beige',
  ];


  String? get selectedCategorieValue => selectedCategorie.value.isEmpty ? null : selectedCategorie.value;
  String? get selectedAgeValue => selectedAge.value.isEmpty ? null : selectedAge.value;
  String? get selectedGenreValue => selectedGenre.value.isEmpty ? null : selectedGenre.value;
  String? get selectedCouleurValue => selectedCouleur.value.isEmpty ? null : selectedCouleur.value;
  String? get selectedTailleValue => selectedTaille.value.isEmpty ? null : selectedTaille.value;

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  @override
  void onInit() {
    super.onInit();
    getProduitData();
  }

  Future<void> getProduitData() async {
    loading.value = true;

    try {

      final box = GetStorage();
      final token = box.read('token');
      final response = await http.get(
        Uri.parse('https://louly.pythonanywhere.com/modifier_produit/$idProduit'),headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      );
      handleAuthStatus(response.statusCode);


      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        nomController.text = data['nom'];
        prixController.text = data['prix'].toString();
        selectedCategorie.value = data['categorie'];
        selectedAge.value = data['age'].toString();
        selectedGenre.value = data['genre'];
        selectedCouleur.value = data['couleur'];

        if (data['categorie'] == "chaussures") {
          tailleChauController.text = data['taille'];
        } else {
          selectedTaille.value = data['taille'];
        }

        imagesAnciennes.value = data['images'].map<Map<String, dynamic>>((img) {
          return {
            'url': img['url'],
            'est_principale': img['est_principale'],
            'supprimer': false,
          };
        }).toList();
      } else {
        Get.snackbar(
          'Erreur',
          'Impossible de charger les données du produit',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Erreur de connexion',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }

    loading.value = false;
  }

  Future<void> modifierProduit() async {
    loading.value = true;

    Map<String, dynamic> data;
    if (selectedCategorie.value == 'chaussures') {
      data = {
        'nom': nomController.text,
        'prix': double.tryParse(prixController.text) ?? 0.0,
        'categorie': selectedCategorie.value,
        'age': selectedAge.value,
        'genre': selectedGenre.value,
        'couleur': selectedCouleur.value,
        'taille': tailleChauController.text,
        'images_a_supprimer': imagesASupprimer.toList(),
        'nouvelles_images': imagesNouvelles
            .map(
              (img) => {
            'image': img['base64'],
            'est_principale': img['est_principale'] ?? false,
          },
        )
            .toList(),
      };
    } else {
      data = {
        'nom': nomController.text,
        'prix': double.tryParse(prixController.text) ?? 0.0,
        'categorie': selectedCategorie.value,
        'age': selectedAge.value,
        'genre': selectedGenre.value,
        'couleur': selectedCouleur.value,
        'taille': selectedTaille.value,
        'images_a_supprimer': imagesASupprimer.toList(),
        'nouvelles_images': imagesNouvelles
            .map(
              (img) => {
            'image': img['base64'],
            'est_principale': img['est_principale'] ?? false,
          },
        )
            .toList(),
      };
    }

    try {
      final box = GetStorage();
      final token = box.read('token');
      final response = await http.post(
        Uri.parse('https://louly.pythonanywhere.com/modifier_produit/$idProduit'),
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
          'Produit modifié avec succès',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          borderRadius: 10,
          margin: EdgeInsets.all(15),
          duration: Duration(seconds: 3),
          isDismissible: true,
          forwardAnimationCurve: Curves.easeOutBack,
        );
        Get.delete<HomeVendeurController>(force: true);
        Get.off(() => Homevendeur(userId: userId));
      } else {
        Get.snackbar(
          'Erreur',
          'Erreur lors de la modification',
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
        'Erreur de connexion',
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

    loading.value = false;
  }

  Future<void> selectImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      images.add(File(picked.path));
      final imageByte = await picked.readAsBytes();
      final base64Image = base64Encode(imageByte);
      imagesNouvelles.add({
        'base64': base64Image,
        'est_pricipale': imagesNouvelles.isEmpty,
      });
    }
  }

  void toggleImageSuppression(int index) {
    imagesAnciennes[index]['supprimer'] = !imagesAnciennes[index]['supprimer'];
    if (imagesAnciennes[index]['supprimer']) {
      imagesASupprimer.add(imagesAnciennes[index]['url']);
    } else {
      imagesASupprimer.remove(imagesAnciennes[index]['url']);
    }
    imagesAnciennes.refresh();
  }

  @override
  void onClose() {
    nomController.dispose();
    prixController.dispose();
    tailleChauController.dispose();
    super.onClose();
  }
}

