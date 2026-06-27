import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/demande_solde_controller.dart';


class Demandesolde extends StatelessWidget {
  final int userId;
  Demandesolde({super.key,required this.userId});

  final DemandeSoldeController ctrl = Get.put(DemandeSoldeController());


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Demande montant")),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                SizedBox(width: double.infinity,height: 40,),
                Row(
                  children: [
                    SizedBox(width: 7,),
                    Text("Saisir le montant",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
                  ],
                ),
                TextField(
                  onChanged: (val) => ctrl.solde.value = val,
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
                SizedBox(height: 10,),
                Row(
                  children: [
                    SizedBox(width: 7,),
                    Text("Numero du telephone",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
                  ],
                ),
                TextField(
                  onChanged: (val) => ctrl.numeroT.value = val,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 20),
                    prefixIcon: const Icon(Icons.phone, color: Colors.black),
                    labelText: 'Numero telephone',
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
                SizedBox(height: 20,),
                Row(
                  children: [
                    SizedBox(width: 7,),
                    Text('Sélectionnez votre plateforme:',style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
                  ],
                ),
                Obx(() => Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: ctrl.plateformes.map((platform) {
                    final imagePath = "images/${platform.toLowerCase()}.png";
                    return Row(
                      children: [
                        Radio<String>(
                          value: platform,
                          groupValue: ctrl.plateformeChoisie.value,
                          onChanged: (val) => ctrl.plateformeChoisie.value = val,
                          activeColor: Colors.black,
                        ),
                        GestureDetector(
                          onTap: () => ctrl.plateformeChoisie.value = platform,
                          child: Image.asset(imagePath, width: 120, height: 120),
                        ),
                      ],
                    );
                  }).toList(),
                )),
                SizedBox(height: 20,),
                ElevatedButton(
                  onPressed: () => ctrl.envoyerDemande(userId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 100, vertical: 25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text("Ajouter la demande",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 20),),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
