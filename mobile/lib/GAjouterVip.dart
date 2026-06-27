import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:get/get.dart';
import 'controllers/AjouterVipController.dart';

class AjouterVip extends StatelessWidget {
  final int userId;
  const AjouterVip({super.key, required this.userId});



  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(AjouterVipControlle(userId));

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(
            "Id:$userId  Niveau:${ctrl.selectedNiveau.value ?? '-'} "
                "durée:${ctrl.selectedDuree.value ?? '-'}")),
      ),
      body: Column(
        children: [
          SizedBox(height: 110),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10),
            width: double.infinity,
            child: Text(
              "Veuillez choisir votre plan d'abonnement",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.all(5),
            width: double.infinity,
            height: 360,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildNiveauContainer(1, Colors.grey[900]!, 300,ctrl),
                _buildNiveauContainer(2, Colors.blue[900]!, 400,ctrl),
                _buildNiveauContainer(3, Colors.red[900]!, 500,ctrl),
              ],
            ),
          ),
          Obx(() => ctrl.msg.value != ""
              ? Text(ctrl.msg.value!,
              style: TextStyle(color: Colors.red, fontSize: 16))
              : SizedBox.shrink()),
          SizedBox(height: 20,),
          ElevatedButton(
            onPressed: () => ctrl.vip(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              padding: EdgeInsets.symmetric(horizontal: 90, vertical: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
                side: BorderSide(color: Colors.black)
              ),
            ),
            child: Text("Valider",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18),),
          ),
        ],
      ),
    );
  }

  Widget _buildNiveauContainer(
      int niveau, Color color, int m, AjouterVipControlle ctrl) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 0),
      width: 133,
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1),
        borderRadius: niveau == 1
            ? BorderRadius.only(
            topLeft: Radius.circular(20),
            bottomLeft: Radius.circular(20))
            : niveau == 2
            ? BorderRadius.zero
            : BorderRadius.only(
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20)),
      ),
      child: Column(children: [
        Container(
          width: double.infinity,
          height: 70,
          padding: EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: color,
            borderRadius: niveau == 1
                ? BorderRadius.only(topLeft: Radius.circular(20))
                : niveau == 2
                ? BorderRadius.zero
                : BorderRadius.only(topRight: Radius.circular(20)),
          ),
          child: Center(
            child: Text(
              "Niveau $niveau",
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20),
            ),
          ),
        ),
        SizedBox(height: 12),
        _buildOption(niveau, 1, "1 mois", color, 1, ctrl),
        Divider(color: color),
        _buildOption(niveau, 3, "3 mois", color, 3, ctrl),
        Divider(color: color),
        _buildOption(niveau, 12, "1 an", color, 10, ctrl),
      ]),
    );
  }

  Widget _buildOption(int niveau, int duree, String texte, Color color,
      int mul, AjouterVipControlle ctrl) {
    return Obx(() {
      final selected = ctrl.selectedNiveau.value == niveau &&
          ctrl.selectedDuree.value == duree;
      return Column(children: [
        Row(children: [
          Radio<int>(
            value: duree,
            groupValue: selected ? duree : null,
            onChanged: (_) {
              ctrl.selectedNiveau.value = niveau;
              ctrl.selectedDuree.value = duree;
            },
            activeColor: color,
          ),
          Text(texte, style: TextStyle(fontSize: 17)),
        ]),
        Text("${ctrl.getPrix(niveau, duree)} UM",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ]);
    });
  }
}
