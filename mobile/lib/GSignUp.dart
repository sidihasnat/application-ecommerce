// import 'dart:convert';
// import 'package:first/GLoginPage1.dart';
// import 'package:flutter/services.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter/material.dart';
//
// class SignUp extends StatefulWidget {
//   const SignUp({super.key});
//
//   @override
//   State<SignUp> createState() => _SignUpState();
// }
//
// class _SignUpState extends State<SignUp> {
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   final TextEditingController telephoneController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController nomBoutiqueController = TextEditingController();
//   final TextEditingController adresseController = TextEditingController();
//   String msg = "";
//
//   @override
//   void dispose() {
//     nameController.dispose();
//     passwordController.dispose();
//     adresseController.dispose();
//     emailController.dispose();
//     telephoneController.dispose();
//     nomBoutiqueController.dispose();
//     adresseController.dispose();
//     super.dispose();
//   }
//
//   void signUp() async {
//     if (nameController.text.isEmpty ||
//         passwordController.text.isEmpty ||
//         telephoneController.text.isEmpty ||
//         emailController.text.isEmpty ||
//         nomBoutiqueController.text.isEmpty ||
//         adresseController.text.isEmpty) {
//       setState(() {
//         msg = "Veuillez remplir tous les champs";
//       });
//       return;
//     }
//     int telephone = int.tryParse(telephoneController.text) ?? 0;
//     if (telephone == 0) {
//       setState(() {
//         msg = "Veuillez entrer un numéro de téléphone valide.";
//       });
//       return;
//     }
//     Map<String, dynamic> userData = {
//       "nom": nameController.text,
//       "email": emailController.text,
//       "mot_de_pass": passwordController.text,
//       "telephone": telephone,
//       "nomBoutique": nomBoutiqueController.text,
//       "adresseBoutique": adresseController.text,
//     };
//     try {
//       var response = await http.post(
//         Uri.parse("https://louly.pythonanywhere.com/auth/signup"),
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode(userData),
//       );
//
//       if (response.statusCode == 200 || response.statusCode == 201) {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => LoginPaget()),
//         );
//       } else {
//         setState(() {
//           msg = "Erreur lors de l'inscription: ${response.statusCode}";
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
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[250],
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             SizedBox(height: 150),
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
//                       offset: const Offset(-2, 9),
//                       blurRadius: 5,
//                     ),
//                   ],
//                   border: Border.all(color: Colors.black26, width: 1),
//                   borderRadius: BorderRadius.circular(15),
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       "Sign Up",
//                       style: TextStyle(
//                         fontSize: 30,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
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
//                       controller: emailController,
//                       decoration: InputDecoration(
//                         contentPadding: const EdgeInsets.symmetric(
//                           vertical: 20,
//                         ),
//                         prefixIcon: const Icon(
//                           Icons.email,
//                           color: Colors.black,
//                         ),
//                         labelText: 'ُEmail',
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
//                       controller: telephoneController,
//                       keyboardType: TextInputType.number,
//                       inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                       obscureText: true,
//                       decoration: InputDecoration(
//                         contentPadding: const EdgeInsets.symmetric(
//                           vertical: 20,
//                         ),
//                         prefixIcon: const Icon(
//                           Icons.phone,
//                           color: Colors.black,
//                         ),
//                         labelText: 'Telephone',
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
//                     SizedBox(height: 16),
//                     TextField(
//                       controller: passwordController,
//                       decoration: InputDecoration(
//                         contentPadding: const EdgeInsets.symmetric(
//                           vertical: 20,
//                         ),
//                         prefixIcon: const Icon(Icons.lock, color: Colors.black),
//                         labelText: 'ُMot de passe',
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
//                     SizedBox(height: 16),
//                     TextField(
//                       controller: adresseController,
//                       decoration: InputDecoration(
//                         contentPadding: const EdgeInsets.symmetric(
//                           vertical: 20,
//                         ),
//                         prefixIcon: const Icon(
//                           Icons.location_on,
//                           color: Colors.black,
//                         ),
//                         labelText: 'Adresse',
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
//                     SizedBox(height: 16),
//
//                     TextField(
//                       controller: nomBoutiqueController,
//                       decoration: InputDecoration(
//                         contentPadding: const EdgeInsets.symmetric(
//                           vertical: 20,
//                         ),
//                         prefixIcon: const Icon(
//                           Icons.store,
//                           color: Colors.black,
//                         ),
//                         labelText: 'Nom da la boutique',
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
//                     if (msg.isNotEmpty)
//                       Row(
//                         children: [
//                           SizedBox(width: 10),
//                           Text(
//                             msg,
//                             style: TextStyle(color: Colors.red, fontSize: 16),
//                           ),
//                         ],
//                       ),
//                     const SizedBox(height: 24),
//                     ElevatedButton(
//                       onPressed: signUp,
//                       style: ElevatedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 125,
//                           vertical: 14,
//                         ),
//                         backgroundColor: Colors.black,
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       child: const Text(
//                         'S\'inscrit',
//                         style: TextStyle(fontSize: 16),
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
import 'dart:convert';
import 'package:first/GLoginPage1.dart';
import 'package:first/MapPickerPage.dart';
import 'package:first/controllers/Sign_up_Controller.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignUp extends StatelessWidget {
  SignUp({super.key});

  final SignUpController controller = Get.put(SignUpController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[250],
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 80),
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
                      offset: const Offset(-2, 9),
                      blurRadius: 5,
                    ),
                  ],
                  border: Border.all(color: Colors.black26, width: 1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Sign Up",
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (val) => controller.name.value = val,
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
                      onChanged: (val) => controller.email.value = val,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 20,
                        ),
                        prefixIcon: const Icon(
                          Icons.email,
                          color: Colors.black,
                        ),
                        labelText: 'ُEmail',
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
                      onChanged: (val) => controller.telephone.value = val,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      obscureText: true,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 20,
                        ),
                        prefixIcon: const Icon(
                          Icons.phone,
                          color: Colors.black,
                        ),
                        labelText: 'Telephone',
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
                    SizedBox(height: 16),
                    TextField(
                      onChanged: (val) => controller.password.value = val,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 20,
                        ),
                        prefixIcon: const Icon(Icons.lock, color: Colors.black),
                        labelText: 'ُMot de passe',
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
                    SizedBox(height: 16),
                    TextField(
                      onChanged: (val) => controller.passwordC.value = val,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 20,
                        ),
                        prefixIcon: const Icon(Icons.lock, color: Colors.black),
                        labelText: 'ُConfirmer mot de passe',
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
                    SizedBox(height: 16),
                    TextField(
                      onChanged: (val) => controller.adresse.value = val,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 20,
                        ),
                        prefixIcon: const Icon(
                          Icons.location_on,
                          color: Colors.black,
                        ),
                        labelText: 'Adresse',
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
                    SizedBox(height: 16),

                    TextField(
                      onChanged: (val) => controller.nomBoutique.value = val,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 20,
                        ),
                        prefixIcon: const Icon(
                          Icons.store,
                          color: Colors.black,
                        ),
                        labelText: 'Nom da la boutique',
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

                    Obx(
                      () => Text(
                        controller.msg.value,
                        style: TextStyle(color: Colors.red),
                      ),
                    ),

                    ElevatedButton.icon(
                      onPressed: () => Get.to(() => MapPickerPage()),
                      icon: Icon(Icons.map,color:Colors.black),
                      label: Text("Choisir l'emplacement",style: TextStyle(fontSize: 18),),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 48,
                          vertical: 17,
                        ),
                        side: BorderSide(color:Colors.black,width: 1),
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    Obx(
                      () => Text(
                        controller.latitude.value != 0 &&
                                controller.longitude.value != 0
                            ? "Position: ${controller.latitude.value}, ${controller.longitude.value}"
                            : "Aucune position choisie",
                        style: TextStyle(color: Colors.black),
                      ),
                    ),

                    const SizedBox(height: 4),
                    ElevatedButton(
                      onPressed: controller.signUp,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 125,
                          vertical: 14,
                        ),
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'S\'inscrit',
                        style: TextStyle(fontSize: 16),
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
