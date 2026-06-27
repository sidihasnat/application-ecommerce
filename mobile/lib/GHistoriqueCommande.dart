import 'package:first/GHome.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:get/get.dart';
import 'controllers/HisCommandeController.dart';

class CommandeHistorique extends StatelessWidget {
  final int userId;

  const CommandeHistorique({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CommandeController(userId: userId));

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
        } else if (controller.errorMessage.value != null) {
          return Center(child: Text(controller.errorMessage.value!));
        } else if (controller.commandes.isEmpty) {
          return const Center(child: Text("Aucune commande trouvée"));
        } else {
          return ListView.builder(
            itemCount: controller.commandes.length,
            itemBuilder: (context, index) {
              final commande = controller.commandes[index];
              final prixOriginal = controller.parseDouble(commande['prix']);
              final reduction = controller.parseDouble(commande['reduction']);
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
                        loadingBuilder: (context, child, progress) {
                          return progress == null
                              ? child
                              : const CircularProgressIndicator(color: Colors.black,);
                        },
                        errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.error, size: 60),
                      )
                          : const Icon(Icons.image_not_supported, size: 60),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              commande['nom_produit']?.toString() ??
                                  'Produit inconnu',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text("Quantité: ${commande['quantite'] ?? 'N/A'}"),
                            Text(
                              "Prix unitaire: ${prixFinal.toStringAsFixed(2)} UM",
                              style: const TextStyle(fontSize: 14),
                            ),
                            if (commande['date_commande'] != null)
                              Text(
                                "Date: ${commande['date_commande'].toString()}",
                                style: const TextStyle(fontSize: 12),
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
                          "Reçu",
                          style: TextStyle(
                              color: Colors.green[800]!, fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }
      }),
    );
  }
}
