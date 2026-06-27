import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'GHomeNavigationPage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'controllers/AjouterProduitController.dart';
import 'package:get/get.dart';


class AjouterProduitPage extends StatelessWidget {
  final int userId;
  const AjouterProduitPage({super.key, required this.userId});



  @override
  Widget build(BuildContext context) {
    final AjouterProduitController ctrl = Get.put(AjouterProduitController(userId));

    Widget _buildImageButton(int index, String label) {
      return Obx(() =>GestureDetector(
        onTap: () => ctrl.choisirImage(index),
        child: Container(
          width: 110,
          height: 90,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black, width: 1),
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
          ),
          child:
          ctrl.images[index] != null
              ? Image.file(ctrl.images[index]!, fit: BoxFit.cover)
              : Center(child: Text(label, textAlign: TextAlign.center)),
        ),
      ));
    }
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Ajouter Produit',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            SizedBox(height: 7),
            TextField(
              controller: ctrl.nomController,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 20),
                prefixIcon: const Icon(
                  Icons.label_important,
                  color: Colors.black,
                ),
                labelText: 'Nom',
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
            SizedBox(height: 10),
            TextField(
              controller: ctrl.prixController,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 20),
                prefixIcon: const Icon(Icons.attach_money, color: Colors.black),
                labelText: 'Prix',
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
            SizedBox(height: 10),
            Obx(() => DropdownButtonFormField<String>(
              value: ctrl.selectedCategorie.value,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(vertical: 20),
                prefixIcon: Icon(Icons.category, color: Colors.black),
                labelText: 'Catégorie',
                labelStyle: const TextStyle(color: Colors.black),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.black),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.black),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: ctrl.categorie.map((categorie) {
                return DropdownMenuItem<String>(
                  value: categorie,
                  child: Text(categorie),
                );
              }).toList(),
              onChanged: (value) {
                ctrl.selectedCategorie.value = value!;
              },
            )),
            SizedBox(height: 10),
            Obx(() => DropdownButtonFormField<String>(
              value: ctrl.selectedCouleur.value,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(vertical: 20),
                prefixIcon: Icon(Icons.color_lens, color: Colors.black),
                labelText: 'Couleurs',
                labelStyle: const TextStyle(color: Colors.black),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.black),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.black),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: ctrl.couleur.map((couleur) {
                return DropdownMenuItem<String>(
                  value: couleur,
                  child: Text(couleur),
                );
              }).toList(),
              onChanged: (value) {
                ctrl.selectedCouleur.value = value!;
              },
            )),
            SizedBox(height: 10),
            Obx(() {
              if (ctrl.selectedCategorie.value != 'chaussures') {
                return DropdownButtonFormField<String>(
                  value: ctrl.selectedTaille.value,
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.symmetric(vertical: 20),
                    prefixIcon: Icon(Icons.straighten, color: Colors.black),
                    labelText: 'Taille',
                    labelStyle: const TextStyle(color: Colors.black),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: ctrl.taille.map((taille) {
                    return DropdownMenuItem<String>(
                      value: taille,
                      child: Text(taille),
                    );
                  }).toList(),
                  onChanged: (value) {
                    ctrl.selectedTaille.value = value!;
                  },
                );
              } else {
                return TextField(
                  controller: ctrl.tailleChauController,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 20),
                    prefixIcon: const Icon(Icons.straighten, color: Colors.black),
                    labelText: 'Taille chaussure',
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
                );
              }
            }),
            SizedBox(height: 10),
            Obx(() => DropdownButtonFormField<String>(
              value: ctrl.selectedAge.value,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(vertical: 20),
                prefixIcon: Icon(Icons.calendar_today, color: Colors.black),
                labelText: 'Âge',
                labelStyle: const TextStyle(color: Colors.black),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.black),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.black),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: ctrl.age.map((age) {
                return DropdownMenuItem<String>(
                  value: age,
                  child: Text(age),
                );
              }).toList(),
              onChanged: (value) {
                ctrl.selectedAge.value = value!;
              },
            )),
            SizedBox(height: 10),
            Obx(() => DropdownButtonFormField<String>(
              value: ctrl.selectedGenre.value,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(vertical: 20),
                prefixIcon: Icon(Icons.wc, color: Colors.black),
                labelText: 'Genre',
                labelStyle: const TextStyle(color: Colors.black),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.black),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.black),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: ctrl.genre.map((genre) {
                return DropdownMenuItem<String>(
                  value: genre,
                  child: Text(genre),
                );
              }).toList(),
              onChanged: (value) {
                ctrl.selectedGenre.value = value!;
              },
            )),
            SizedBox(height: 20),
            Center(
              child: Text(
                "Veuillez sélectionner des images",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w400),
              ),
            ),
            SizedBox(height: 20),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageButton(0, "image pricipale"),
                SizedBox(height: 7),
                _buildImageButton(1, "imege 2"),
                SizedBox(height: 7),
                _buildImageButton(2, "image 3"),
                SizedBox(height: 7),
                _buildImageButton(3, "image 4"),
              ],
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: ctrl.envoyerProduit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text("Ajouter le produit",style: TextStyle(fontSize: 20),),
            ),
          ],
        ),
      ),
    );
  }
}
