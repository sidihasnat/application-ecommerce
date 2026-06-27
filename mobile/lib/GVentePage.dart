import 'package:first/GVenteHistorique.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/VentePageController.dart';


class Ventepage extends StatelessWidget {
  final int userId;
  final VenteController controller = Get.put(VenteController());

  Ventepage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    controller.initController(userId);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Mes Vente",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Colors.black,));
        }

        if (controller.errorMessage.value != null) {
          return Center(child: Text(controller.errorMessage.value!));
        }

        if (controller.commandes.isEmpty) {
          return const Center(child: Text("Aucune commande trouvée"));
        }

        return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(width: 15),
                  Text(
                    "Ventes des commandes",
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 47),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VenteHistorique(userId: userId),
                        ),
                      );
                    },
                    icon: Icon(Icons.chevron_right, size: 35),
                  ),
                ],
              ),
              SizedBox(height: 10,),
              Expanded(
                child: ListView.builder(
                  itemCount: controller.commandes.length,
                  itemBuilder: (context, index) {
                    final commande = controller.commandes[index];
                    final prixOriginal = controller.parseDouble(commande['prix']);
                    final reduction = controller.parseDouble(commande['reduction']);
                    final telephone = controller.parseDouble(commande['telephone']);
                    final prixFinal = prixOriginal * (1 - reduction / 100);

                    return Card(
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
                              loadingBuilder: (context,
                                  child,
                                  progress,) {
                                return progress == null
                                    ? child
                                    : const CircularProgressIndicator(color: Colors.black,);
                              },
                              errorBuilder:
                                  (context, error, stackTrace) =>
                              const Icon(Icons.error, size: 60),
                            )
                                : const Icon(
                              Icons.image_not_supported,
                              size: 60,
                            ),

                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    commande['nom_produit']?.toString() ??
                                        'Produit inconnu',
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

                                  if (commande['telephone'] != null)
                                    Text(
                                      "Telephone: ${telephone.toStringAsFixed(0)}",
                                      style: TextStyle(fontSize: 14),
                                    ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.green[50]!,
                                border: Border.all(color: Colors.green[800]!, width: 1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                "Payé",
                                style: TextStyle(
                                    color: Colors.green[800]!,
                                    fontSize: 18
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ]
        );
      }),
    );
  }
}