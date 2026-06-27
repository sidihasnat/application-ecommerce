import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/HisRetraitController.dart';

class HistoriqueRetrait extends StatelessWidget {
  final int userId;
  const HistoriqueRetrait({required this.userId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HistoriqueRetraitController(userId));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Historique Retrait",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: controller.refreshData,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator(color: Colors.black,));
        } else if (controller.error.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Erreur: ${controller.error.value}"),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: controller.refreshData,
                  child: Text("Réessayer"),
                ),
              ],
            ),
          );
        } else if (controller.historiques.isEmpty) {
          return Center(child: Text("Aucun historique disponible."));
        } else {
          return RefreshIndicator(
            onRefresh: controller.fetchHistorique,
            color: Colors.white,
            backgroundColor: Colors.black,
            child: ListView.builder(
              itemCount: controller.historiques.length,
              itemBuilder: (context, index) {
                final item = controller.historiques[index];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    leading: Icon(Icons.money_off, color: Colors.black),
                    title: Text("Montant: ${item['montant']} MRU"),
                    subtitle: Text(
                        "Plateforme: ${item['plateforme']}\n"
                            "Numéro: ${item['numero']}\n"
                            "Date: ${item['date_demande']}"),
                    trailing: Text(
                      item['statut'],
                      style: TextStyle(
                        color: item['statut'] == 'accepte'
                            ? Colors.green
                            : item['statut'] == 'refuse'
                            ? Colors.red
                            : Colors.orange,
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        }
      }),
    );
  }
}