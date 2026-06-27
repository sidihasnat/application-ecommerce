import 'dart:convert';
import 'package:first/GLoginPage1.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';

class Produit {
  final int id;
  final String nom;
  final String image;
  final double prix;
  final double note;
  final String genre;
  final String age;
  final String categorie;
  final int reduction;
  final int dateRemise;

  Produit({
    required this.id,
    required this.nom,
    required this.image,
    required this.prix,
    required this.note,
    required this.categorie,
    required this.genre,
    required this.age,
    required this.reduction,
    required this.dateRemise
  });

  factory Produit.fromJson(Map<String, dynamic> json) {
    return Produit(
      id: json['id'],
      nom: json['nom'],
      image: json['url_image'],
      prix: double.tryParse(json['prix'].toString()) ?? 0.0,
      note: double.tryParse(json['note'].toString()) ?? 0.0,
      categorie: json['categorie'],
      genre: json['genre'],
      age: json['age'],
      reduction: json['reduction'],
      dateRemise: json['dateRemise'] ?? 0,
    );
  }
}

class HomeVendeurController extends GetxController {
  final RxList<Produit> produits = <Produit>[].obs;
  final RxBool isLoading = true.obs;
  final Rx<int?> reductionAjouter = Rx<int?>(null);
  final Rx<int?> dateReduction = Rx<int?>(null);

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> fecthProduits(int userId) async {
    try {
      final box = GetStorage();
      final token = box.read('token');

      isLoading.value = true;
      final response = await http.get(
        Uri.parse('https://louly.pythonanywhere.com/homeVendeur/$userId',),headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      );
      handleAuthStatus(response.statusCode);

      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        produits.value = data.map((e) => Produit.fromJson(e)).toList();
        print(produits);
      } else {
        print("Erreur recent: ${response.body}");
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> supprimer(int id, int userId) async {

    final box = GetStorage();
    final token = box.read('token');
    final response = await http.delete(
      Uri.parse('https://louly.pythonanywhere.com/suprimmerP/$id'),headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    );
    handleAuthStatus(response.statusCode);
    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      Get.snackbar(
        'Succès',
        'Produit supprimé avec succès',
        snackPosition: SnackPosition.BOTTOM,
      );
      fecthProduits(userId);
    } else {
      print("Erreur recent: ${response.body}");
    }
  }

  Future<void> ajouterReduction(int idProduit, int userId) async {
    if (reductionAjouter.value == null || dateReduction.value == null) return;

    final box = GetStorage();
    final token = box.read('token');

    final response = await http.post(
      Uri.parse('https://louly.pythonanywhere.com/ajouterReduction'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
        'idP': idProduit,
        'reduction': reductionAjouter.value,
        'dateRemise': dateReduction.value,
      }),
    );
    handleAuthStatus(response.statusCode);

    if (response.statusCode == 200) {
      Get.snackbar(
        'Succès',
        'Remise ajoutée avec succès',
        snackPosition: SnackPosition.TOP,
      );
      await fecthProduits(userId);
    } else {
      Get.snackbar(
        'Erreur',
        'Erreur du service',
        snackPosition: SnackPosition.BOTTOM,
      );
      print(response.body);
    }
  }

  void ajouterR(int r, int idP, int userId, BuildContext context) {
    final TextEditingController remiseAController = TextEditingController(text: r.toString());
    final TextEditingController dateController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Ajouter une réduction",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setLocalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: remiseAController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly
                    ],
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(vertical: 20),
                      prefixIcon: const Icon(Icons.percent, color: Colors.black),
                      labelText: 'Reduction',
                      labelStyle: const TextStyle(color: Colors.black),
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.black),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.black),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  SizedBox(height: 5,),
                  TextField(
                    controller: dateController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly
                    ],
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(vertical: 20),
                      prefixIcon: const Icon(Icons.calendar_today, color: Colors.black),
                      labelText: 'Durée de la réduction (jours)',
                      labelStyle: const TextStyle(color: Colors.black),
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.black),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.black),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          actions: [
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(horizontal: 41, vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: Colors.black),
                    ),
                  ),
                  child: Text("Annuler"),
                ),
                SizedBox(width: 5),
                ElevatedButton(
                  onPressed: () {
                    int remiseA = int.tryParse(remiseAController.text) ?? 0;
                    int dateA = int.tryParse(dateController.text) ?? 0;
                    if (remiseA != null || dateA != null) {
                      reductionAjouter.value = remiseA;
                      dateReduction.value = dateA;
                      Navigator.of(context).pop();
                      ajouterReduction(idP, userId);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(horizontal: 35, vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: Colors.black),
                    ),
                  ),
                  child: Text("Confirmer"),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}



