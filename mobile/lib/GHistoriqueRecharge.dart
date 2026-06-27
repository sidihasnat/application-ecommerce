import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/HisRechargeController.dart';
import 'DownloadPdf.dart';

class HistoriqueRecharge extends StatelessWidget {
  final int userId;
  const HistoriqueRecharge({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HistoriqueRechargeController(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Historique Recharge",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Colors.black,));
        } else if (controller.historiques.isEmpty) {
          return const Center(child: Text("Aucun historique disponible."));
        } else {
          return ListView.builder(
            itemCount: controller.historiques.length,
            itemBuilder: (context, index) {
              final item = controller.historiques[index];
              return Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.monetization_on_outlined, size: 40, color: Colors.green),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Montant: ${item['montant']} MRU",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Plateforme: ${item['plateforme']}",
                            style: const TextStyle(color: Colors.black54),
                          ),
                          Text(
                            "Date: ${item['date_demande']}",
                            style: const TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item['statut'],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: item['statut'] == 'acceptee'
                                ? Colors.green
                                : item['statut'] == 'refusee'
                                ? Colors.red
                                : Colors.orange,
                          ),
                        ),
                        if (item['statut'] == 'acceptee')
                          const SizedBox(height: 6),
                        if (item['statut'] == 'acceptee')
                          ElevatedButton(
                            onPressed: () => controller.downloadAndOpenPDF(item['id']),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              "Reçu PDF",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        }
      }),
    );
  }
}
