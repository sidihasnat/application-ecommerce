import 'dart:convert';
import 'package:first/GLoginPage1.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../GHomeNavigationPage.dart';
import 'package:get_storage/get_storage.dart';

class LoginController extends GetxController {
  var username = ''.obs;
  var password = ''.obs;
  var msg = ''.obs;

  final box = GetStorage();


  void login() async {
    try {
      final response = await http.post(
        Uri.parse('https://louly.pythonanywhere.com/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nom': username.value, 'mot_de_pass': password.value}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];

        box.write('token', token);

        final userId = _extractUserIdFromToken(token);

        Get.offAll(() => HomeNavigationPage(userId: userId));
      } else {
        msg.value = "Nom d'utilisateur ou mot de passe incorrect";
      }
    } catch (e) {
      msg.value = "Erreur de connexion au serveur: $e";
    }
  }
}
int _extractUserIdFromToken(String token) {
  final parts = token.split('.');
  if (parts.length != 3) {
    throw Exception('JWT invalide');
  }

  final payload = base64Url.normalize(parts[1]);
  final payloadMap = json.decode(utf8.decode(base64Url.decode(payload)));

  if (payloadMap is! Map<String, dynamic>) {
    throw Exception('Payload non valide');
  }

  return payloadMap['user_id'];
}

