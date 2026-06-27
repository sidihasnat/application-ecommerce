import 'package:first/GLoginPage1.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';

class RechargeSoldeController extends GetxController {
  final solde = TextEditingController();
  final picker = ImagePicker();

  var platformeChoisi = Rxn<String>();
  var images = Rxn<File>();

  List<String> platforme = ["Bankily", "Sedad", "Masrvi"];

  void handleAuthStatus(int statusCode) {
    if (statusCode == 401) {
      final box = GetStorage();
      box.remove('token');
      Get.offAll(() => LoginPaget());
    }
  }

  Future<void> choisirImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      images.value = File(picked.path);
    }
  }

  Future<void> recharge(int userId) async {
    if (images.value == null) {
      Get.showSnackbar(
        GetSnackBar(
          message: "Vous devez sélectionner l'image de paiement",
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    if (solde.text.isEmpty || platformeChoisi.value == null) {
      Get.showSnackbar(
        GetSnackBar(
          message: "Veillez remplir tous les champs",
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
          snackPosition: SnackPosition.BOTTOM,
          borderRadius: 10,
        ),
      );
      return;
    }

    String? imagesBase64;

    if (images.value != null) {
      final bytes = await images.value!.readAsBytes();
      final base64Image = base64Encode(bytes);
      imagesBase64 = base64Image;
    }

    Map<String, dynamic> data = {
      'id_utilisateur': userId,
      'montant': solde.text,
      'platforme': platformeChoisi.value,
    };
    if (imagesBase64 != null) {
      data['images'] = imagesBase64;
    }
    final box = GetStorage();
    final token = box.read('token');

    final response = await http.post(
      Uri.parse("https://louly.pythonanywhere.com/recharge_demande"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
    );

    handleAuthStatus(response.statusCode);
    print(jsonEncode(data));

    if (response.statusCode == 200) {
      Get.back();
      Get.showSnackbar(
        GetSnackBar(
          message: "Ajouté avec succès",
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
          snackPosition: SnackPosition.BOTTOM,
          margin: EdgeInsets.all(15),
          isDismissible: true,
          borderRadius: 10,
        ),
      );
    } else {
      print("Erreur: ${response.body}");
    }
  }

  @override
  void onClose() {
    solde.dispose();
    super.onClose();
  }
}


