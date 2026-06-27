import 'package:first/GHomeVendeur.dart';
import 'package:first/GHomeNavigationPage.dart';
import 'package:first/GSolde.dart';
import 'package:first/GajouterProduit.dart';
import 'package:first/GchPass.dart';
import 'package:first/SplashScreen.dart';
import 'package:flutter/material.dart';
import 'GHome.dart';
import 'GLoginPage1.dart';
import 'LoginPage.dart';
import 'GHomeVendeur.dart';
import 'Gmodifier.dart';
import 'GVip.dart';
import 'GAjouterVip.dart';
import 'GNavigationBarPage1.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'GHomeNavigationPage.dart';
import 'app_theme.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'local_db.dart';


void main() async {
  await GetStorage.init();
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await LocalDB.initDB();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mon App Flutter',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
      ),
      home: SplashScreen(),
    );
  }
}
