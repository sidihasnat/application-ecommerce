import 'package:first/GLoginPage1.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:get/get.dart';

class SoldeController extends GetxController {
  var soldeUSer = Rxn<int>();

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> fecthSolde(int userId) async {
    final box = GetStorage();
    final token = box.read('token');

    final response = await http.get(
      Uri.parse('https://louly.pythonanywhere.com/solde/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
    );

    handleAuthStatus(response.statusCode);

    print("Status CodeSuiii: ${response.statusCode}");
    print("Response Body: ${response.body}");
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      soldeUSer.value = data[0]['solde'];
    } else {
      print("Erreur recent: ${response.body}");
    }
  }

  @override
  void onInit() {
    super.onInit();
  }
}

