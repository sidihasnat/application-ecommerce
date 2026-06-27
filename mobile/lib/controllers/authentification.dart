import 'package:first/GLoginPage1.dart';
import 'package:get_storage/get_storage.dart';

final box = GetStorage();
final token = box.read('token');
void handleAuthStatus(int statusCode) {
  if (statusCode == 401) {
    final box = GetStorage();
    box.remove('token');
    Get.offAll(() => LoginPaget());
  }
}

headers: {
'Content-Type': 'application/json',
'Authorization': 'Bearer $token',
},

handleAuthStatus(response.statusCode);