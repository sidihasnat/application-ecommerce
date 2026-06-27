import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

Future<void> downloadAndOpenPDF(int rechargeId) async {
  final url = 'https://louly.pythonanywhere.com/recu_recharge/$rechargeId'; // endpoint backend
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/recu_$rechargeId.pdf');
    await file.writeAsBytes(response.bodyBytes);
    await OpenFile.open(file.path);
  } else {
    Get.snackbar("Erreur", "Impossible de télécharger le reçu");
  }
}
