import 'package:first/GLoginPage1.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class NavigationController extends GetxController {
  var soldeUser = 0.obs;
  var selectedIndex = 0.obs;
  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> fetchSolde(int userId) async {
    try {
      final box = GetStorage();
      final token = box.read('token');
      final response = await GetConnect().get(
        'https://louly.pythonanywhere.com/solde/$userId',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != null) {
        handleAuthStatus(response.statusCode!);
      }
      if (response.statusCode == 200) {
        final data = response.body;
        soldeUser.value = data[0]['solde'];
      } else {
        print("Erreur recent: ${response.body}");
      }
    } catch (e) {
      print("Erreur de connexion: $e");
    }
  }
}


