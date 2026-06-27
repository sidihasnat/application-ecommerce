import 'package:first/GDemandeSolde.dart';
import 'package:first/GHistoriqueRecharge.dart';
import 'package:first/GHistoriqueRetrait.dart';
import 'package:first/GRechargeSolde.dart';
import 'package:first/controllers/HisRechargeController.dart';
import 'package:first/controllers/HisRetraitController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/SoldeController.dart';

class Solde extends StatelessWidget {
  final int userId;

  const Solde({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SoldeController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fecthSolde(userId);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Solde",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Column(children: [
              SizedBox(height: 180),
              Row(
                children: [
                  Text("Solde ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25)),
                  Obx(() => Text(
                    " ${controller.soldeUSer.value ?? 0} MRU",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25, color: Colors.green[900]),
                  )),
                ],
              ),
              SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  Get.to(() => rechargeSolde(userId: userId));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 105, vertical: 20),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(color: Colors.black)
                  ),
                ),
                child: Text("Recharger", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
              ),
              SizedBox(height: 5),
              ElevatedButton(
                onPressed: () {
                  Get.to(() => Demandesolde(userId: userId));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 121, vertical: 20),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(color: Colors.black)
                  ),
                ),
                child: Text("Retirer", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
              ),
              SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Historique de recharge",
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Get.delete<HistoriqueRechargeController>(force: true);
                      Get.to(() => HistoriqueRecharge(userId: userId));
                    },
                    icon: Icon(Icons.chevron_right, size: 30),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Historique de retrait",
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Get.delete<HistoriqueRetraitController>(force: true);
                      Get.to(() => HistoriqueRetrait(userId: userId));
                    },
                    icon: Icon(Icons.chevron_right, size: 30),
                  ),
                ],
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
