import 'package:first/GLoginPage1.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class Produit {
  final int id;
  final String nom;
  final String image;
  final double prix;
  final int quantite;

  Produit({
    required this.id,
    required this.nom,
    required this.image,
    required this.prix,
    required this.quantite,
  });

  factory Produit.fromJson(Map<String, dynamic> json) {
    return Produit(
      id: json['id'],
      nom: json['nom'],
      image: json['url_image'],
      prix: double.tryParse(json['prix'].toString()) ?? 0.0,
      quantite: int.tryParse(json['quantite'].toString()) ?? 0,
    );
  }
}

class StockController extends GetxController {
  var quantiteAjouter = Rxn<int>();
  var produits = <Produit>[].obs;

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> fecthProduits(int userId) async {
    final box = GetStorage();
    final token = box.read('token');
    final response = await http.get(
      Uri.parse('https://louly.pythonanywhere.com/stockVendeur/$userId'),
        headers: {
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
  }

  Future<void> modifierStock(int idProduit, int userId) async {
    if (quantiteAjouter.value == null) return;

    final box = GetStorage();
    final token = box.read('token');

    final response = await http.post(
      Uri.parse('https://louly.pythonanywhere.com/chStock'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
        'idP': idProduit,
        'quantite': quantiteAjouter.value,
      }),
    );
    handleAuthStatus(response.statusCode);

    if (response.statusCode == 200) {
          Get.snackbar(
            'Succès',
            'Modifié avec succès',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
            borderRadius: 10,
            margin: EdgeInsets.all(15),
            duration: Duration(seconds: 3),
            isDismissible: true,
            forwardAnimationCurve: Curves.easeOutBack,
          );
      await fecthProduits(userId);
    } else {
      Get.showSnackbar(
        GetSnackBar(
          message: "Erreur lors de la prolongation",
          duration: Duration(seconds: 2),
        ),
      );
      print(response.body);
    }
  }

  void changerQ(int q, int idP, int userId, BuildContext context) {
    final TextEditingController quantiteAController = TextEditingController(text: q.toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Modifier le stock",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setLocalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: quantiteAController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly
                    ],
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(vertical: 20),
                      prefixIcon: const Icon(Icons.inventory, color: Colors.black),
                      labelText: 'En stock',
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
                    int quantiteA = int.tryParse(quantiteAController.text) ?? 0;
                    if (quantiteA != null) {
                      quantiteAjouter.value = quantiteA;
                      Navigator.of(context).pop();
                      modifierStock(idP, userId);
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

