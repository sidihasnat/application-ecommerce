import 'package:first/controllers/FavoriteController.dart';
import 'package:first/controllers/PanierController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'controllers/navigation_controller.dart';
import 'GHome.dart';
import 'GPagePanier.dart';
import 'Profile.dart';
import 'GRechargeSolde.dart';

class NavigationBarPage1 extends StatelessWidget {
  final int userId;
  NavigationBarPage1({super.key, required this.userId});

  final NavigationController navController = Get.put(NavigationController());

  final List<String> App = ['Home', 'Panier', 'Favoris', 'Profile'];

  @override
  Widget build(BuildContext context) {
    navController.fetchSolde(userId);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Obx(() => Text(
          App[navController.selectedIndex.value],
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
        )),
        centerTitle: true,
        leading: GestureDetector(
          onTap: () => ZoomDrawer.of(context)!.toggle(),
          child: const Icon(Icons.menu, color: Colors.black),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 5.0),
            child: Center(
              child: Row(
                children: [
                  Obx(() => GestureDetector(
                    onTap: () => navController.fetchSolde(userId),
                    child: Text(
                      '${navController.soldeUser.value} MRU',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )),
                  IconButton(
                    icon: Icon(Icons.add_circle_outline, color: Colors.black, size: 28),
                    onPressed: () => Get.to(() => rechargeSolde(userId: userId)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Obx(() => getPage(navController.selectedIndex.value)),
      bottomNavigationBar: Container(
        margin: EdgeInsets.all(12),
        height: 70,
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border.all(color: Colors.black, width: 1),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 5,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Theme(
            data: Theme.of(context).copyWith(
              navigationBarTheme: NavigationBarThemeData(
                labelTextStyle: MaterialStateProperty.resolveWith<TextStyle>((states) {
                  return TextStyle(color: Colors.white);
                }),
              ),
            ),
            child: Obx(() => NavigationBar(
              overlayColor: MaterialStateProperty.all(Colors.transparent),
              backgroundColor: Colors.transparent,
              indicatorColor: Colors.transparent,
              selectedIndex: navController.selectedIndex.value,
              onDestinationSelected: (int index) {
                navController.selectedIndex.value = index;
              },
              destinations: [
                buildNavItem(Icons.home, "Accueil", 0),
                buildNavItem(Icons.shopping_cart, "Panier", 1),
                buildNavItem(Icons.favorite, "Favoris", 2),
                buildNavItem(Icons.person, "Profil", 3),
              ],
            )),
          ),
        ),
      ),
    );
  }

  NavigationDestination buildNavItem(IconData icon, String label, int itemIndex) {
    return NavigationDestination(
      icon: Obx(() {
        bool isSelected = navController.selectedIndex.value == itemIndex;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              width: isSelected ? 30 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 4),
            Icon(icon, color: Colors.white),
          ],
        );
      }),
      label: label,
    );
  }

  Widget getPage(int index) {
    switch (index) {
      case 0:
        return Home(userId: userId);
      case 1:
        Get.delete<PanierController>(force: true);
        return PanierPage(userId: userId);
      case 2:
        Get.delete<FavoriteController>(force: true);
        return Favorite(userId: userId);
      case 3:
        return ProfilePage(userId: userId);
      default:
        return Home(userId: userId);
    }
  }
}
