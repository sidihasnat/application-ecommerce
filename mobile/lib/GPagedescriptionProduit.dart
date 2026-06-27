import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/ProduitController.dart';


class PageDescriptionProduit extends StatelessWidget {
  final int userId;
  final int produitId;

  const PageDescriptionProduit({
    super.key,
    required this.userId,
    required this.produitId
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
        ProduitController(userId: userId, produitId: produitId),
        tag: 'produit_$produitId'
    );

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(
            controller.produit.value?.nom ?? "Chargement..."
        )),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Colors.black,));
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(controller.errorMessage.value),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: controller.fetchProduitsDesc,
                  child: const Text("Réessayer"),
                ),
              ],
            ),
          );
        }

        final produit = controller.produit.value!;
        final prixFinal = produit.prix * (1 - (produit.reduction / 100));

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image du produit
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(
                    "https://louly.pythonanywhere.com/${produit.image}",
                    height: 300,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.broken_image, size: 100),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Nom du produit
              Text(
                produit.nom,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Note et avis
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.yellow),
                  const SizedBox(width: 5),
                  Text(
                    "${produit.note} (${produit.nb} avis)",
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Prix
              Row(
                children: [
                  if (produit.reduction > 0) ...[
                    Text(
                      "${produit.prix.toStringAsFixed(0)} MRU",
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      "${prixFinal.toStringAsFixed(0)} MRU",
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        "-${produit.reduction}%",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ] else
                    Text(
                      "${produit.prix.toStringAsFixed(0)} MRU",
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),

              const Divider(height: 30, thickness: 1),

              // Informations du produit
              _buildInfoRow("Catégorie", produit.genre),
              _buildInfoRow("Tranche d'âge", produit.age),
              _buildInfoRow("Couleur", produit.couleur),
              _buildInfoRow("Taille", produit.taille),
              _buildInfoRow("Téléphone", produit.telephoneV.toString()),

              const SizedBox(height: 30),

              // Boutons d'action
              Column(
                children: [
                  // Bouton Ajouter au panier
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: controller.ajouterAuPanier,
                      icon: const Icon(Icons.shopping_cart, color: Colors.white, size: 25),
                      label: const Text(
                        "Ajouter au panier",
                        style: TextStyle(fontSize: 18),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        if (produit.hasLocation) {
                          controller.ouvrirCarte();
                        } else {
                          Get.snackbar(
                            'Information',
                            'Localisation du vendeur non disponible.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.redAccent,
                            colorText: Colors.white,
                            borderRadius: 10,
                            margin: const EdgeInsets.all(15),
                            duration: const Duration(seconds: 3),
                            isDismissible: true,
                            forwardAnimationCurve: Curves.easeOutBack,
                          );
                        }
                      },
                      icon: const Icon(Icons.location_on, color: Colors.blue, size: 25),
                      label: const Text(
                        "Voir la localisation du vendeur",
                        style: TextStyle(fontSize: 16, color: Colors.blue),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.blue),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),


                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              "$label :",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}