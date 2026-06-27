import 'package:first/GLoginPage1.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CommandeController extends GetxController {
  final int userId;

  CommandeController({required this.userId});

  var commandes = [].obs;
  var isLoading = true.obs;
  var errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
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

      final box = GetStorage();
      final token = box.read('token');

      isLoading.value = true;
      final response = await http.get(
        Uri.parse("https://louly.pythonanywhere.com/commandes_utilisateur_recu/$userId"),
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

  double parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }
}

