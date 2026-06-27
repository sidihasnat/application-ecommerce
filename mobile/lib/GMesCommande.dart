import 'package:first/GHistoriqueCommande.dart';
import 'package:first/GPagedescriptionProduit.dart';
import 'package:first/product_details.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/CommandesController.dart';

class PageCommandesUtilisateur extends StatelessWidget {
  final int userId;

  const PageCommandesUtilisateur({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final CommandesController controller = Get.put(CommandesController());

    controller.fetchCommandes(userId);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Mes Commandes",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Colors.black,));
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(child: Text(controller.errorMessage.value));
        }

        if (controller.commandes.isEmpty) {
          return const Center(child: Text("Aucune commande trouvée"));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(width: 15),
                Text(
                  "Historique des commandes",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 20),
                IconButton(
                  onPressed: () {
                    Get.to(() => CommandeHistorique(userId: userId));
                  },
                  icon: Icon(Icons.chevron_right, size: 35),
                ),
              ],
            ),
            SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: controller.commandes.length,
                itemBuilder: (context, index) {
                  final commande = controller.commandes[index];
                  final prixOriginal = controller.parseDouble(commande['prix']);
                  final reduction = controller.parseDouble(commande['reduction']);
                  final prixFinal = prixOriginal * (1 - reduction / 100);

                  return GestureDetector(
                    onTap: () {
                      Get.to(() => ProductDetails(
                        loggedInUserId: userId,
                        productId: commande['id_produit'],
                      ));
                    },
                    child: Card(
                      margin: const EdgeInsets.all(8),
                      elevation: 3,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            commande['url_image'] != null
                                ? Image.network(
                              "https://louly.pythonanywhere.com/${commande['url_image']}",
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, progress) {
                                return progress == null
                                    ? child
                                    : const CircularProgressIndicator(color: Colors.black,);
                              },
                              errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.error, size: 60),
                            )
                                : const Icon(
                              Icons.image_not_supported,
                              size: 60,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    commande['nom_produit']?.toString() ?? 'Produit inconnu',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Quantité: ${commande['quantite'] ?? 'N/A'}",
                                  ),
                                  Text(
                                    "Prix unitaire: ${prixFinal.toStringAsFixed(2)} UM",
                                    style: TextStyle(fontSize: 14),
                                  ),
                                  if (commande['date_commande'] != null)
                                    Text(
                                      "Date: ${commande['date_commande'].toString()}",
                                      style: TextStyle(fontSize: 12),
                                    ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () => controller.updateStatut(commande['id'], userId),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 5,
                                ),
                                side: BorderSide(
                                  color: Colors.black,
                                  width: 1,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text("Reçu"),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
