import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/PanierController.dart';

class PanierPage extends StatelessWidget {
  final int userId;

  const PanierPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PanierController(userId: userId));

    return Scaffold(
      body: Obx(() => controller.isLoading.value
          ? Center(child: CircularProgressIndicator(color: Colors.black,))
          : controller.produits.isEmpty
          ? Center(child: Text("Votre panier est vide."))
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: controller.produits.length,
              itemBuilder: (context, index) {
                final p = controller.produits[index];
                return Card(
                  margin: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 90,
                          height: 100,
                          child: Image.network(
                            "https://louly.pythonanywhere.com//${p['url_image']}",
                            fit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p['nom'],
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                              SizedBox(height: 4),
                              p['reduction']>0?
                              Row(
                                children: [
                                  Text(
                                    "${p['prix']} ",
                                    style: TextStyle(
                                      fontSize: 17,
                                      decoration:
                                      TextDecoration.lineThrough,
                                    ),
                                  ),
                                  Text("${double.parse(p['prix_final']).toStringAsFixed(2)} UM",style: TextStyle(fontSize: 16),),
                                ],
                              ):
                              Text("${p['prix']} MRU",style: TextStyle(fontSize: 17),),
                              SizedBox(height: 4),
                              Row(
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.remove,size: 20,),
                                    onPressed: () {
                                      if (p['quantite'] > 1) {
                                        controller.modifierQuantite(p['id'], p['quantite'] - 1);
                                      }
                                    },
                                  ),
                                  Text("${p['quantite']}",style: TextStyle(fontSize: 16),),
                                  IconButton(
                                    icon: Icon(Icons.add,size: 20,),
                                    onPressed: () {
                                      controller.modifierQuantite(p['id'], p['quantite'] + 1);
                                    },
                                  ),
                                  Spacer(),
                                  IconButton(
                                    icon: Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => controller.supprimerProduit(p['id']),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: controller.commander,
              child: Text("Commande Total: ${controller.total.toStringAsFixed(2)} UM",style: TextStyle(fontSize: 19,fontWeight: FontWeight.bold),),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                padding: EdgeInsets.symmetric(horizontal: 50, vertical: 18),
                side: BorderSide(color: Colors.black, width: 1),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          )
        ],
      )),
    );
  }
}