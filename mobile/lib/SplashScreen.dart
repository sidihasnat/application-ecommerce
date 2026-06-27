// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:first/GLoginPage1.dart';
// import 'package:first/off.dart';
// import 'package:first/on.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:jwt_decoder/jwt_decoder.dart';
// import 'LoginPage.dart';
// import 'GHomeNavigationPage.dart';
// import 'data_sync_service.dart';
//
//
// class SplashScreen extends StatelessWidget {
//   final box = GetStorage();
//   SplashScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     Future.delayed(const Duration(seconds: 2), () async {
//       final token = box.read('token');
//
//       if (token != null && !JwtDecoder.isExpired(token)) {
//         Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
//
//         int userId = decodedToken['user_id'];
//         var connectivity = await Connectivity().checkConnectivity();
//         if (connectivity != ConnectivityResult.none) {
//           print('!!!!!!AVEC CONNECTION');
//
//           try {
//             await DataSyncService.syncAllDataFromServer();
//           } catch (e) {
//             print("Erreur lors de la synchronisation : $e");
//           }
//
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (context) => const OnConnectionPage()),
//           );
//         } else {
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (context) => const OffConnectionPage()),
//           );
//         }
//
//
//         Get.offAll(() => HomeNavigationPage(userId: userId));
//       } else {
//         box.remove('token');
//         Get.offAll(() => LoginPaget());
//       }
//     });
//
//     return const Scaffold(
//       body: Center(child: CircularProgressIndicator(color: Colors.black,)),
//     );
//   }
// }
import 'package:first/GLoginPage1.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;

import 'GHomeNavigationPage.dart';
import 'data_sync_service.dart';

class SplashScreen extends StatelessWidget {
  final box = GetStorage();
  SplashScreen({super.key});

  Future<bool> _canReachServer() async {
    try {
      var connectivity = await Connectivity().checkConnectivity();
      if (connectivity == ConnectivityResult.none) {
        return false;
      }

      final response = await http.get(
        Uri.parse('https://louly.pythonanywhere.com/api/test'),
        headers: {
          'Connection': 'close',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 3));

      return response.statusCode == 200;
    } catch (e) {
      print('Erreur de connectivité: $e');
      return false;
    }
  }


  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 2), () async {
      final token = box.read('token');

      if (token != null && !JwtDecoder.isExpired(token)) {
        Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
        int userId = decodedToken['user_id'];

        bool canReachServer = await _canReachServer();

        if (canReachServer) {
          try {
            await DataSyncService.syncAllDataFromServer();
          } catch (e) {
            Get.snackbar(
              'Erreur de synchronisation',
              'Passage en mode hors ligne.',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.orange,
              colorText: Colors.white,
              duration: const Duration(seconds: 3),
            );
          }

        } else {
          Get.snackbar(
            'Mode Hors ligne',
            'Utilisation des données locales.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.blue,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
          );
        }

        Get.offAll(() => HomeNavigationPage(userId: userId));
      } else {
        box.remove('token');
        Get.offAll(() => LoginPaget());
      }
    });

    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(color: Colors.black),
      ),
    );
  }
}