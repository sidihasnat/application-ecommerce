import 'package:first/GLoginPage1.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:get/get.dart';

class VenteController extends GetxController {
  final RxList<dynamic> commandes = <dynamic>[].obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  late int userId;

  void initController(int id) {
    userId = id;
    fetchCommandes();
  }

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> fetchCommandes() async {
    try {
      isLoading.value = true;
      errorMessage.value = null;
      final box = GetStorage();
      final token = box.read('token');

      final response = await http.get(
        Uri.parse(
          "https://louly.pythonanywhere.com/vente/$userId",
        ),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
      );
      handleAuthStatus(response.statusCode);


      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          commandes.value = data;
        } else {
          throw Exception("Format de données invalide");
        }
      } else {
        throw Exception("Erreur serveur: ${response.statusCode}");
      }
    } catch (e) {
      errorMessage.value = "Erreur: ${e.toString()}";
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateStatut(int commandeId) async {
    final box = GetStorage();
    final token = box.read('token');
    final response = await http.put(
      Uri.parse("https://louly.pythonanywhere.com/modifier_statut_commande/$commandeId"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
    );
    handleAuthStatus(response.statusCode);


    if (response.statusCode == 200) {
      fetchCommandes();
    }
  }

  double parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }
}


