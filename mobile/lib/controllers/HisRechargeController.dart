import 'package:first/GLoginPage1.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';



class HistoriqueRechargeController extends GetxController {
  final int userId;
  HistoriqueRechargeController(this.userId);

  var historiques = <dynamic>[].obs;
  var isLoading = true.obs;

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

  Future<void> downloadAndOpenPDF(int rechargeId) async {

    final box = GetStorage();
    final token = box.read('token');

    final url = 'https://louly.pythonanywhere.com/recu_recharge/$rechargeId';

    try {

      final box = GetStorage();
      final token = box.read('token');

      final response = await http.get(Uri.parse(url),
        headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },);

      handleAuthStatus(response.statusCode);

      if (response.statusCode == 200) {
        final dir = await getTemporaryDirectory();
        final filePath = '${dir.path}/recu_$rechargeId.pdf';
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        final result = await OpenFile.open(file.path);

        if (result.type != ResultType.done) {
          Get.snackbar("Erreur", "Impossible d’ouvrir le fichier : ${result.message}");
        }

      } else {
        print("Erreur HTTP: ${response.statusCode}");
        Get.snackbar("Erreur", "Impossible de télécharger le reçu");
      }
    } catch (e) {
      print("Exception : $e");
      Get.snackbar("Erreur", "Une erreur est survenue : $e");
    }
  }


  Future<void> fetchHistorique() async {
    try {

      final box = GetStorage();
      final token = box.read('token');

      final url = Uri.parse('https://louly.pythonanywhere.com/historique_recharge/$userId');
      final response = await http.get(url,headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      );
      handleAuthStatus(response.statusCode);
      if (response.statusCode == 200) {
        historiques.value = jsonDecode(response.body);
      } else {
        print('Erreur de chargement: ${response.body}');
      }
    } catch (e) {
      print('Erreur: $e');
    } finally {
      isLoading.value = false;
    }
  }
}

