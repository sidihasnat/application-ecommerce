// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'GHomeNavigationPage.dart';
// import 'GSignUp.dart';
// import 'GchPass.dart';
//
// class LoginPaget extends StatefulWidget {
//   const LoginPaget({super.key});
//
//   @override
//   State<LoginPaget> createState() => _LoginPagetState();
// }
//
// class _LoginPagetState extends State<LoginPaget> {
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   String msg = '';
//
//   void login() async {
//     try {
//       final username = nameController.text;
//       final password = passwordController.text;
//
//       final response = await http.post(
//         Uri.parse('https://louly.pythonanywhere.com/auth/login'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'nom': username, 'mot_de_pass': password}),
//       );
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         final userId = data['id'];
//
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => HomeNavigationPage(userId: userId),
//             ),
//           );
//       } else {
//         setState(() {
//           msg = "Nom d'utilisateur ou mot de passe incorrect";
//         });
//       }
//     } catch (e) {
//       setState(() {
//         msg = "Erreur de connexion au serveur: $e";
//       });
//     }
//   }
//
//   @override
//   void dispose() {
//     nameController.dispose();
//     passwordController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[250],
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             SizedBox(height: 150,),
//             Padding(
//               padding: const EdgeInsets.all(26.0),
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   vertical: 32.0,
//                   horizontal: 24.0,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.grey,
//                       spreadRadius: 0,
//                       offset: Offset(-2, 9),
//                       blurRadius: 5,
//                     ),
//                   ],
//                   border: Border.all(color: Colors.black26, width: 1),
//                   borderRadius: BorderRadius.circular(15),
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Image.asset('images/Logo.jpg', width: 170),
//                     const SizedBox(height: 24),
//                     TextField(
//                       controller: nameController,
//                       decoration: InputDecoration(
//                         contentPadding: const EdgeInsets.symmetric(
//                           vertical: 20,
//                         ),
//                         prefixIcon: const Icon(
//                           Icons.person,
//                           color: Colors.black,
//                         ),
//                         labelText: 'Nom d\'utilisateur',
//                         labelStyle: const TextStyle(color: Colors.black),
//                         enabledBorder: OutlineInputBorder(
//                           borderSide: const BorderSide(color: Colors.black),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderSide: const BorderSide(color: Colors.black),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     TextField(
//                       controller: passwordController,
//                       obscureText: true,
//                       decoration: InputDecoration(
//                         contentPadding: const EdgeInsets.symmetric(
//                           vertical: 20,
//                         ),
//                         prefixIcon: const Icon(Icons.lock, color: Colors.black),
//                         labelText: 'Mot de passe',
//                         labelStyle: const TextStyle(color: Colors.black),
//                         enabledBorder: OutlineInputBorder(
//                           borderSide: const BorderSide(color: Colors.black),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderSide: const BorderSide(color: Colors.black),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 10),
//                     if (msg.isNotEmpty)
//                       Text(msg, style: TextStyle(color: Colors.red)),
//                     const SizedBox(height: 14),
//                     ElevatedButton(
//                       onPressed: login,
//                       style: ElevatedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 105,
//                           vertical: 14,
//                         ),
//                         backgroundColor: Colors.black,
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       child: const Text(
//                         'Se connecter',
//                         style: TextStyle(fontSize: 16),
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     Row(
//                       children: [
//                         TextButton(
//                           onPressed: () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(builder: (context) => SignUp()),
//                             );
//                           },
//                           child: const Text(
//                             'Créez un compte',
//                             style: TextStyle(color: Colors.black, fontSize: 16),
//                           ),
//                         ),
//                       ],
//                     ),
//                     Align(
//                       alignment: Alignment.centerLeft,
//                       child: TextButton(
//                         onPressed: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(builder: (context) => chPass()),
//                           );
//                         },
//                         child: const Text(
//                           'mot de passe oublié??',
//                           style: TextStyle(color: Colors.black, fontSize: 16),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/login_controller.dart';
import 'GSignUp.dart';
import 'GchPass.dart';

class LoginPaget extends StatelessWidget {
  LoginPaget({super.key});
  final LoginController controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[250],
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 150),
            Padding(
              padding: const EdgeInsets.all(26.0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 32.0,
                  horizontal: 24.0,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey,
                      spreadRadius: 0,
                      offset: Offset(-2, 9),
                      blurRadius: 5,
                    ),
                  ],
                  border: Border.all(color: Colors.black26, width: 1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('images/Logo.jpg', width: 170),
                    const SizedBox(height: 24),
                    TextField(
                      onChanged: (val) => controller.username.value = val,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 20,
                        ),
                        prefixIcon: const Icon(
                          Icons.person,
                          color: Colors.black,
                        ),
                        labelText: 'Nom d\'utilisateur',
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
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (val) => controller.password.value = val,
                      obscureText: true,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 20,
                        ),
                        prefixIcon: const Icon(Icons.lock, color: Colors.black),
                        labelText: 'Mot de passe',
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
                    ),
                    const SizedBox(height: 10),
                    Obx(() => controller.msg.isNotEmpty
                        ? Text(
                      controller.msg.value,
                      style: TextStyle(color: Colors.red),
                    )
                        : SizedBox.shrink()),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: controller.login,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 105,
                          vertical: 14,
                        ),
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Se connecter',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            Get.to(() => SignUp());
                          },
                          child: const Text(
                            'Créez un compte',
                            style: TextStyle(color: Colors.black, fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () {
                          Get.to(() => chPass());
                        },
                        child: const Text(
                          'mot de passe oublié??',
                          style: TextStyle(color: Colors.black, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
