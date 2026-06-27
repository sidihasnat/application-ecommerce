import 'package:first/GHomeVendeur.dart';
import 'package:first/GLoginPage1.dart';
import 'package:first/GMesCommande.dart';
import 'package:first/GSolde.dart';
import 'package:first/GStock.dart';
import 'package:first/GVentePage.dart';
import 'package:first/GVip.dart';
import 'package:first/controllers/AjouterVipController.dart';
import 'package:first/controllers/CommandesController.dart';
import 'package:first/controllers/SoldeController.dart';
import 'package:first/controllers/StockController.dart';
import 'package:first/controllers/VentePageController.dart';
import 'package:flutter/material.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:get/get.dart';

class Menupage extends StatelessWidget {
  final int userId;
  const Menupage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => ZoomDrawer.of(context)!.close(),
              child: Icon(Icons.arrow_back, color: Colors.white, size: 35),
            ),
            SizedBox(height: 20),
            Column(
              children: [
                ListTile(
                  leading: Icon(Icons.home_outlined, color: Colors.white, size: 30),
                  title: Text("Home", style: TextStyle(color: Colors.white, fontSize: 20)),
                ),
                ListTile(
                  leading: Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 30),
                  title: Text("Mes Produits", style: TextStyle(color: Colors.white, fontSize: 20)),
                  onTap: () {
                    Get.delete<Homevendeur>(force: true);
                    Get.to(() => Homevendeur(userId: userId));}
                ),
                ListTile(
                  leading: Icon(Icons.checkroom_outlined, color: Colors.white, size: 30),
                  title: Text("Stock", style: TextStyle(color: Colors.white, fontSize: 20)),
                  onTap: () {
                    Get.delete<StockController>(force: true);
                    Get.to(() => Stock(userId: userId));}
                ),
                ListTile(
                  leading: Icon(Icons.star_outline, color: Colors.white, size: 30),
                  title: Text("Vip", style: TextStyle(color: Colors.white, fontSize: 20)),
                  onTap: () {
                    Get.delete<AjouterVipControlle>(force: true);
                    Get.to(() => Vip(userId: userId));}
                ),
                ListTile(
                  leading: Icon(Icons.attach_money_outlined, color: Colors.white, size: 30),
                  title: Text("Solde", style: TextStyle(color: Colors.white, fontSize: 20)),
                  onTap: () {
                    Get.delete<SoldeController>(force: true);
                    Get.to(() => Solde(userId: userId));}
                ),
                ListTile(
                  leading: Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 30),
                  title: Text("Mes Commandes", style: TextStyle(color: Colors.white, fontSize: 15)),
                  onTap: () {
                    Get.delete<CommandesController>(force: true);
                    Get.to(() => PageCommandesUtilisateur(userId: userId));}
                ),
                ListTile(
                  leading: Icon(Icons.assignment_turned_in_outlined, color: Colors.white, size: 30),
                  title: Text("Mes Ventes", style: TextStyle(color: Colors.white, fontSize: 15)),
                  onTap: () {
                    Get.delete<VenteController>(force: true);
                    Get.to(() => Ventepage(userId: userId));}
                ),
                ListTile(
                  leading: Icon(Icons.logout_outlined, color: Colors.white, size: 30),
                  title: Text("Déconnexion", style: TextStyle(color: Colors.white, fontSize: 15)),
                  onTap: () => Get.offAll(() => LoginPaget()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

