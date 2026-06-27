import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'controllers/StockController.dart';


class Stock extends StatelessWidget {
  final int userId;

  const Stock({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StockController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fecthProduits(userId);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Stock",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
        ),
        centerTitle: true,
      ),
      body: Obx(() => controller.produits.isEmpty
          ? Center(child: CircularProgressIndicator(color: Colors.black,))
          : Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(width: double.infinity),
          Expanded(
            child: ListView.builder(
              itemCount: controller.produits.length,
              scrollDirection: Axis.vertical,
              itemBuilder: (context, index) {
                final produit = controller.produits[index];
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  margin: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey,
                        spreadRadius: 0,
                        offset: Offset(-3, 5),
                        blurRadius: 5,
                      ),
                    ],
                    border: Border.all(color: Colors.grey, width: 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.network(
                          "https://louly.pythonanywhere.com/" + produit.image,
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgres) {
                            if (loadingProgres == null)
                              return child;
                            return Center(
                              child: CircularProgressIndicator(color: Colors.black,),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(Icons.broken_image, size: 100);
                          },
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              produit.nom,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              '${produit.prix} UM',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 5),
                      Column(
                        children: [
                          Text(
                            'Quantité: ${produit.quantite}',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                          ElevatedButton(
                            onPressed: () => controller.changerQ(produit.quantite, produit.id, userId, context),
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 1,
                              ),
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              textStyle: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text("Modifier le stock"),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      )),
    );
  }
}
