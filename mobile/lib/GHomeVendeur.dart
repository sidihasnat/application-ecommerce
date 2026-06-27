import 'package:flutter/services.dart';
import 'package:first/GajouterProduit.dart';
import 'package:flutter/material.dart';
import 'Gmodifier.dart';
import 'controllers/HomeVendeurController.dart';
import 'package:get/get.dart';


class Homevendeur extends StatelessWidget {
  final int userId;

  const Homevendeur({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final HomeVendeurController controller = Get.put(HomeVendeurController());

    controller.fecthProduits(userId);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Votre Produits",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.produits.isEmpty) {
          return Center(child: CircularProgressIndicator(color: Colors.black,));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(width: double.infinity),
            ElevatedButton(
              onPressed: () {
                Get.to(() => AjouterProduitPage(userId: userId));
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: 135,
                  vertical: 15,
                ),
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                textStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text("Ajouter un produit"),
            ),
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
                            width: 115,
                            height: 115,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child,loadingProgres){
                              if(loadingProgres == null)
                                return child;
                              return Center(
                                child: CircularProgressIndicator(color: Colors.black,),
                              );
                            },
                            errorBuilder: (context, error, stackTrace){
                              return Icon(Icons.broken_image,size: 100,);
                            },
                          ),
                        ),
                        SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                produit.nom,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: Colors.yellow,
                                    size: 21,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    '(${produit.note})',
                                    style: TextStyle(fontSize: 17),
                                  ),
                                ],
                              ),
                              SizedBox(height: 5),
                              Text(
                                '${produit.prix} UM',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${produit.reduction} %',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 7,),
                                  if(produit.dateRemise!=0)
                                    Text(
                                      '${produit.dateRemise} JR',
                                      style: TextStyle(
                                          fontSize: 17,fontWeight: FontWeight.bold

                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 5),
                        Column(
                          children: [
                            ElevatedButton(
                              onPressed: () {controller.supprimer(produit.id, userId);},
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 0,
                                ),
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                textStyle: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text("suprimmer"),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Get.to(() => ModifierProduitPage(
                                  idProduit: produit.id,
                                  userId: userId,
                                ));
                              },
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 23,
                                  vertical: 0,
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
                              child: Text("modifier"),
                            ),
                            ElevatedButton(
                              onPressed: () {controller.ajouterR(produit.reduction, produit.id, userId, context);},
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 17,
                                  vertical: 0,
                                ),
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                textStyle: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text("Réduction"),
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
        );
      }),
    );
  }
}
