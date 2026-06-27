import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/RechargeSoldeController.dart';

class rechargeSolde extends StatelessWidget {
  final int userId;

  const rechargeSolde({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(RechargeSoldeController());

    return Scaffold(
      appBar: AppBar(title: Text("Recharge solde")),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                SizedBox(width: double.infinity, height: 40),
                Row(
                  children: [
                    SizedBox(width: 7),
                    Text(
                      "Saisir le montant",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                TextField(
                  controller: controller.solde,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 20),
                    prefixIcon: const Icon(Icons.attach_money, color: Colors.black),
                    labelText: 'Solde',
                    labelStyle: const TextStyle(color: Colors.black),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.black),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.black),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 20),
                Row(
                  children: [
                    SizedBox(width: 7),
                    Text(
                      'Sélectionnez votre plateforme:',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Column(
                  children: controller.platforme.map((platform) {
                    String imagePath;
                    switch (platform) {
                      case "Bankily":
                        imagePath = 'images/bankily.png';
                        break;
                      case "Sedad":
                        imagePath = 'images/sedad.png';
                        break;
                      case "Masrvi":
                        imagePath = 'images/masrvi.png';
                        break;
                      default:
                        imagePath = 'images/default.png';
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Obx(() => Radio<String>(
                            value: platform,
                            groupValue: controller.platformeChoisi.value,
                            activeColor: Colors.black,
                            onChanged: (String? value) {
                              controller.platformeChoisi.value = value;
                            },
                          )),
                          SizedBox(width: 10),
                          GestureDetector(
                            onTap: () {
                              controller.platformeChoisi.value = platform;
                            },
                            child: Image.asset(
                              imagePath,
                              width: 120,
                              height: 120,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    SizedBox(width: 7),
                    Text(
                      'Image de capture d\'ecran',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                _buildImageButton(controller),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => controller.recharge(userId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 85, vertical: 25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    "Confirmer la demande",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageButton(RechargeSoldeController controller) {
    return GestureDetector(
      onTap: () => controller.choisirImage(),
      child: Container(
        width: 110,
        height: 90,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 1),
          borderRadius: BorderRadius.circular(10),
          color: Colors.white,
        ),
        child: Obx(() => controller.images.value != null
            ? Image.file(controller.images.value!, fit: BoxFit.cover)
            : Center(child: Text("image", textAlign: TextAlign.center))),
      ),
    );
  }
}