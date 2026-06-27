import 'dart:convert';
import 'package:first/GLoginPage1.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:palette_generator/palette_generator.dart';
import 'dart:io';
import 'package:get/get.dart';
import 'package:first/controllers/HomeController.dart';
import 'package:first/models/Models.dart';


class CategoryController extends GetxController {
  final RxList<Produit> categorieProduits = <Produit>[].obs;
  final RxList<Produit> filteredProduits = <Produit>[].obs;

  final RxString selectedColor = 'Tous'.obs;
  final RxString selectedGenre = 'Tous'.obs;
  final RxString selectedAge = 'Tous'.obs;
  final RxBool isLoading = false.obs;

  late final int userId;
  late final String categorie;

  final List<String> colors = [
    'Tous',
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
  final List<String> genres = ['Tous', 'Homme', 'Femme'];
  final List<String> ages = ['Tous', 'Adulte', 'Enfant', 'Adolescents'];

  void initialize(String categoryName, int userIdParam) {
    categorie = categoryName;
    userId = userIdParam;
    fetchCategorieProduits();
  }
  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }


  Future<void> fetchCategorieProduits() async {
    isLoading.value = true;

    final box = GetStorage();
    final token = box.read('token');

    try {
      final response = await http.get(
        Uri.parse('https://louly.pythonanywhere.com/categorie/${categorie.toLowerCase()}/$userId'),
          headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
      },);

          handleAuthStatus(response.statusCode);

      if (response.statusCode == 200) {
        print(response.body);
        final List data = jsonDecode(response.body);
        categorieProduits.value = data.map((e) => Produit.fromJson(e)).toList();
        filteredProduits.value = List.from(categorieProduits);
      } else {
        print("Erreur: ${response.body}");
        Get.snackbar(
          'Erreur',
          'Impossible de charger les produits',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print("Erreur de connexion: $e");
      Get.snackbar(
        'Erreur',
        'Erreur de connexion',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }

    isLoading.value = false;
  }

  Future<void> choisitImageEtC() async {
    final picker = ImagePicker();
    final FileP = await picker.pickImage(source: ImageSource.gallery);
    if (FileP == null) return;

    try {
      final image = Image.file(File(FileP.path));
      final palette = await PaletteGenerator.fromImageProvider(
        FileImage(File(FileP.path)),
      );

      final Color? dominantColor = palette.dominantColor?.color;

      if (dominantColor != null) {
        String detectedColorName = getClosestColorName(dominantColor);
        selectedColor.value = detectedColorName;
        applyFilters();
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Erreur lors du traitement de l\'image',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  String getClosestColorName(Color color) {
    Map<String, Color> colorMap = {
      'noir': Colors.black,
      'blanc': Colors.white,
      'gris': Colors.grey,
      'bleu': Colors.blue,
      'rouge': Colors.red,
      'vert': Colors.green,
      'jaune': Colors.yellow,
      'marron': Color(0xFF8B4513),
      'rose': Colors.pink,
      'violet': Colors.purple,
      'orange': Colors.orange,
      'marine': Color(0xFF000080),
      'beige': Color(0xFFF5F5DC),
    };

    double minDistance = double.infinity;
    String closestColor = 'tous';

    colorMap.forEach((name, refColor) {
      double distance =
          (color.red - refColor.red) * (color.red - refColor.red) +
              (color.green - refColor.green) * (color.green - refColor.green) +
              (color.blue - refColor.blue) *
                  (color.blue - refColor.blue).toDouble();

      if (distance < minDistance) {
        minDistance = distance;
        closestColor = name;
      }
    });
    return closestColor;
  }

  void applyFilters() {
    filteredProduits.value = categorieProduits.where((produit) {
      final matchesColor =
          selectedColor.value == 'Tous' ||
              produit.couleur.toLowerCase() == selectedColor.value.toLowerCase();
      final matchesGenre =
          selectedGenre.value == 'Tous' || produit.genre == selectedGenre.value;
      final matchesAge =
          selectedAge.value == 'Tous' || produit.age == selectedAge.value;
      return matchesColor && matchesGenre && matchesAge;
    }).toList();
  }

  void updateColorFilter(String value) {
    selectedColor.value = value;
    applyFilters();
  }

  void updateGenreFilter(String value) {
    selectedGenre.value = value;
    applyFilters();
  }

  void updateAgeFilter(String value) {
    selectedAge.value = value;
    applyFilters();
  }

  Future<void> favorite(int idProduit) async {
    try {

      final box = GetStorage();
      final token = box.read('token');

      final response = await http.post(
        Uri.parse('https://louly.pythonanywhere.com/favori'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({'id': userId, 'id_produit': idProduit}),
      );
      handleAuthStatus(response.statusCode);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['message'] == "Deja enregistré") {
          Get.snackbar(
            'Information',
            'Ce produit est déjà dans vos favoris.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            borderRadius: 10,
            margin: EdgeInsets.all(15),
            duration: Duration(seconds: 3),
            isDismissible: true,
            forwardAnimationCurve: Curves.easeOutBack,
          );
        } else {
          Get.snackbar(
            'Succès',
            'Ajouté avec succès aux favoris',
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
      } else {
        throw Exception('Failed to toggle favorite');
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Une erreur est survenue',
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
}

