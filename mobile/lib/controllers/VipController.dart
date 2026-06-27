import 'package:first/GLoginPage1.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';

class VipInfoE {
  final int id;
  final String duree;
  final int niveau;

  VipInfoE({required this.id, required this.duree, required this.niveau});

  factory VipInfoE.fromJson(Map<String, dynamic> json) {
    return VipInfoE(
      id: json['id'],
      duree: json['date_exp'] ?? "Aucune date d'expiration",
      niveau: json['vip_niveau'],
    );
  }
}

class VipController extends GetxController {
  final int userId;

  VipController(this.userId);

  var listv = <VipInfoE>[].obs;
  var selectedDureeAjouter = RxnInt();
  var isLoading = false.obs;

  final Map<int, int> prixNiveau = {1: 100, 2: 200, 3: 300};

  final Map<int, int> prixMois = {1: 50, 3: 140, 12: 500};

  @override
  void onInit() {
    super.onInit();
    fetchVip();
  }
  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> fetchVip() async {
    isLoading.value = true;
    try {
      final box = GetStorage();
      final token = box.read('token');
      final response = await http.get(
        Uri.parse('https://louly.pythonanywhere.com/getvip/$userId'),
        headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      );
      handleAuthStatus(response.statusCode);
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        listv.value = data.map((e) => VipInfoE.fromJson(e)).toList();
      } else {
        print("Erreur recent: ${response.body}");
      }
    } catch (e) {
      print("Erreur de connexion: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> upgradeVip() async {
    int currentLevel = listv[0].niveau;
    int nextLevel = currentLevel + 1;

    int? prix = prixNiveau[nextLevel];
    if (prix == null) {
      Get.snackbar('Erreur', 'Niveau invalide ou pas de prix défini');
      return;
    }

    final box = GetStorage();
    final token = box.read('token');
    final response = await http.post(
      Uri.parse('https://louly.pythonanywhere.com/upgradeVip'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'id': userId, 'niveau': nextLevel, 'prix': prix}),
    );
    handleAuthStatus(response.statusCode);

    if (response.statusCode == 200 || response.statusCode == 201) {
      Get.snackbar(
        'Succès',
        'Plan changé avec succès',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        borderRadius: 10,
        margin: EdgeInsets.all(15),
        duration: Duration(seconds: 3),
        isDismissible: true,
        forwardAnimationCurve: Curves.easeOutBack,
      );
      await fetchVip();
    }else if (response.statusCode == 400) {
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
    } else {
      print("Erreur: ${response.body}");
      Get.snackbar('Erreur', 'Erreur lors du changement de plan');
    }
  }

  Future<void> prolongerAbonnement() async {
    if (selectedDureeAjouter.value == null) return;

    int duree = selectedDureeAjouter.value!;
    int? prix = prixMois[duree];

    if (prix == null) {
      Get.snackbar('Erreur', 'Durée invalide ou pas de prix défini');
      return;
    }

    final box = GetStorage();
    final token = box.read('token');

    final response = await http.post(
      Uri.parse('https://louly.pythonanywhere.com/prolongerAbonnement'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    body: jsonEncode({'id': userId, 'mois': duree, 'prix': prix}),
    );
    handleAuthStatus(response.statusCode);

    if (response.statusCode == 200) {
      Get.snackbar(
        'Succès',
        'Abonnement prolongé avec succès',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        borderRadius: 10,
        margin: EdgeInsets.all(15),
        duration: Duration(seconds: 3),
        isDismissible: true,
        forwardAnimationCurve: Curves.easeOutBack,
      );
      await fetchVip();
    }else if (response.statusCode == 400) {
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
      Get.snackbar('Erreur', 'Erreur lors de la prolongation');
      print(response.body);
    }
  }
}
