import 'package:first/GNavigationBarPage1.dart';
import 'package:flutter/material.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'GMenuPage.dart';

class HomeNavigationPage extends StatelessWidget {
  final int userId;
  const HomeNavigationPage({super.key,required this.userId});

  @override
  Widget build(BuildContext context) {
    return ZoomDrawer(
      angle: 0,
      mainScreenScale: 0.1,
      borderRadius: 40,
      menuScreen: Menupage(userId: userId,),
      mainScreen: NavigationBarPage1(userId: userId),
    );
  }
}
