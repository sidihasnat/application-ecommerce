import 'package:first/GLoginPage1.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HistoriqueRetraitController extends GetxController {
  final int userId;
  HistoriqueRetraitController(this.userId);

  final historiques = <dynamic>[].obs;
  final isLoading = false.obs;
  final error = RxString('');

  @override
  void onInit() {
    super.onInit();
    fetchHistorique();
  }

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> fetchHistorique() async {
    try {

      isLoading(true);
      error('');
      final box = GetStorage();
      final token = box.read('token');
      final url = Uri.parse('https://louly.pythonanywhere.com/historique_retrait/$userId');
      final response = await http.get(url,headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      );
      handleAuthStatus(response.statusCode);

      if (response.statusCode == 200) {
        historiques.assignAll(jsonDecode(response.body));
      } else {
        throw Exception('Erreur de chargement: ${response.statusCode}');
      }
    } catch (e) {
      error(e.toString());
      print('Erreur: $e');
    } finally {
      isLoading(false);
    }
  }

  void refreshData() async {
    await fetchHistorique();
  }
}

