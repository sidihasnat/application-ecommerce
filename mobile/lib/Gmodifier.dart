import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/modifierController.dart';

class ModifierProduitPage extends StatelessWidget {
  final int userId;
  final int idProduit;

  ModifierProduitPage({required this.idProduit, required this.userId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ModifierProduitController(userId,idProduit));

    return Scaffold(
      appBar: AppBar(title: Text("Modifier Produit")),
      body: Obx(() => controller.loading.value
          ? Center(child: CircularProgressIndicator(color: Colors.black,))
          : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TextField(
                controller: controller.nomController,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 20,
                  ),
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
                controller: controller.prixController,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 20,
                  ),
                  prefixIcon: const Icon(
                    Icons.attach_money,
                    color: Colors.black,
                  ),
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
              Obx(() => DropdownButtonFormField(
                value: controller.selectedCategorieValue,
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
                items: controller.categorie.map((categorie) {
                  return DropdownMenuItem<String>(
                    value: categorie,
                    child: Text(categorie),
                  );
                }).toList(),
                onChanged: (value) {
                  controller.selectedCategorie.value = value ?? '';
                },
              )),
              SizedBox(height: 10),
              SizedBox(height: 10),
              Obx(() => DropdownButtonFormField(
                value: controller.selectedCouleurValue,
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
                items: controller.couleur.map((couleur) {
                  return DropdownMenuItem<String>(
                    value: couleur,
                    child: Text(couleur),
                  );
                }).toList(),
                onChanged: (value) {
                  controller.selectedCouleur.value = value ?? '';
                },
              )),
              SizedBox(height: 10),
              Obx(() => controller.selectedCategorie.value != 'chaussures'
                  ? DropdownButtonFormField(
                value: controller.selectedTailleValue,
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
                items: controller.taille.map((taille) {
                  return DropdownMenuItem<String>(
                    value: taille,
                    child: Text(taille),
                  );
                }).toList(),
                onChanged: (value) {
                  controller.selectedTaille.value = value ?? '';
                },
              )
                  : TextField(
                controller: controller.tailleChauController,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(vertical: 20),
                  prefixIcon: const Icon(
                    Icons.straighten,
                    color: Colors.black,
                  ),
                  labelText: 'taille',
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
              )),
              SizedBox(height: 10),
              Obx(() => DropdownButtonFormField(
                value: controller.selectedAgeValue,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(vertical: 20),
                  prefixIcon: Icon(Icons.calendar_today, color: Colors.black),
                  labelText: 'Age',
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
                items: controller.age.map((age) {
                  return DropdownMenuItem<String>(
                    value: age,
                    child: Text(age),
                  );
                }).toList(),
                onChanged: (value) {
                  controller.selectedAge.value = value ?? '';
                },
              )),
              SizedBox(height: 10),
              Obx(() => DropdownButtonFormField(
                value: controller.selectedGenreValue,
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
                items: controller.genre.map((genre) {
                  return DropdownMenuItem<String>(
                    value: genre,
                    child: Text(genre),
                  );
                }).toList(),
                onChanged: (value) {
                  controller.selectedGenre.value = value ?? '';
                },
              )),
              SizedBox(height: 20),
              Text(
                "Images anciennes (sélectionner pour supprimer)",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Obx(() => ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: controller.imagesAnciennes.length,
                itemBuilder: (context, index) {
                  return Row(
                    children: [
                      Image.network(
                        "https://louly.pythonanywhere.com/" +
                            controller.imagesAnciennes[index]['url'],
                        width: 80,
                        height: 80,
                      ),
                      Checkbox(
                        value: controller.imagesAnciennes[index]['supprimer'],
                        onChanged: (bool? value) {
                          controller.toggleImageSuppression(index);
                        },
                      ),
                    ],
                  );
                },
              )),
              SizedBox(height: 20),
              Text(
                "Ajouter des nouvelles images",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              ElevatedButton(
                onPressed: controller.selectImage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: 100,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Text(
                  'Ajouter une image',
                  style: TextStyle(fontSize: 18),
                ),
              ),
              SizedBox(height: 5),
              Obx(() => ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: controller.images.length,
                itemBuilder: (context, index) {
                  if (controller.images[index] != null) {
                    return Container(
                      margin: EdgeInsets.only(bottom: 8),
                      child: Image.file(
                        controller.images[index]!,
                        width: 150,
                        height: 120,
                      ),
                    );
                  } else {
                    return Container();
                  }
                },
              )),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: controller.modifierProduit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: 98,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Text(
                  'Modifier le produit',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      )),
    );
  }
}