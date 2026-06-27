import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:first/product_details.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:palette_generator/palette_generator.dart';
import 'dart:io';
import 'GPagedescriptionProduit.dart';
import 'controllers/HomeController.dart';
import 'controllers/FavoriteController.dart';
import 'controllers/CategoryController.dart';
import 'package:get/get.dart';
import 'package:first/models/Models.dart';


class Home extends StatelessWidget {
  final int userId;
  const Home({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController(userId));

    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value && controller.recentProduits.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Colors.black,));
        }

        return SingleChildScrollView(
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Catégories
                  Container(
                    height: 100,
                    margin: EdgeInsets.only(top: 10, bottom: 10),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: controller.categories.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 5),
                          child: ActionChip(
                            backgroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 15,
                            ),
                            avatar: CircleAvatar(
                              backgroundColor: Colors.white,
                              radius: 30,
                              backgroundImage: AssetImage(
                                controller.categories[index]["image"]!,
                              ),
                            ),
                            label: Text(
                              controller.categories[index]["nom"]!,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16.5,
                              ),
                            ),
                            onPressed: () { Get.to(() => CategoryPage(userId: userId,categorie: controller.categories[index]["nom"]!));
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: Colors.black, width: 1),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  SizedBox(height: 10),

                  _buildSectionHeader(
                    title: "Produits récents",
                    onSeeAll: () => Get.to(() => RecentProductsPage(userId: userId)),
                  ),

                  SizedBox(height: 5),

                  _buildProductList(controller.recentProduits, controller),

                  SizedBox(height: 10),

                  _buildSectionHeader(
                    title: "Recommandés",
                    onSeeAll: () => Get.to(() => TopProductsPage(userId: userId)),
                  ),

                  _buildProductList(controller.topProduits, controller),
                ],
              ),
            ),
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        backgroundColor:Colors.black,
        foregroundColor:Colors.white,
        onPressed: controller.refreshData,
        child: Icon(Icons.refresh),
        mini: true,
      ),
    );
  }

  Widget _buildSectionHeader({required String title, required VoidCallback onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          onPressed: onSeeAll,
          icon: Icon(Icons.chevron_right, size: 30),
        ),
      ],
    );
  }

  Widget _buildProductList(RxList<Produit> produits, HomeController controller) {
    return Container(
      height: 320,
      child: ListView.builder(
        itemCount: produits.length,
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final produit = produits[index];
          double prixFinal = produit.prix * (1 - (produit.reduction / 100));

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey, width: 1),
            ),
            margin: EdgeInsets.only(right: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  height: 220,
                  child: Stack(
                    children: [
                      GestureDetector(
                        onTap: () {
                          Get.to(() => ProductDetails(
                            loggedInUserId: userId,
                            productId: produit.id,
                          ));
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: AspectRatio(
                            aspectRatio: 3 / 4,
                            child: AspectRatio(
                              aspectRatio: 3 / 4,
                              child: CachedNetworkImage(
                                imageUrl: "https://louly.pythonanywhere.com/" + produit.image,
                                fit: BoxFit.cover,
                                placeholder: (context, url) =>
                                    Center(child: CircularProgressIndicator(color: Colors.black)),
                                errorWidget: (context, url, error) =>
                                    Icon(Icons.broken_image, size: 100),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 10,
                        top: 10,
                        child: Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: ElevatedButton(
                            onPressed: () => controller.toggleFavorite(produit.id),
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.all(0),
                              minimumSize: Size(5, 5),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Icon(
                              Icons.favorite,
                              color: Colors.red,
                              size: 30,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        produit.nom,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.yellow),
                          Text('(${produit.note} )', style: TextStyle(fontSize: 14)),
                          Icon(Icons.person, color: Colors.black, size: 16),
                          Text("${produit.nb}", style: TextStyle(fontSize: 14)),
                        ],
                      ),
                      SizedBox(height: 5),
                      Row(
                        children: [
                          if (produit.reduction > 0) ...[
                            Text(
                              "${produit.prix.toStringAsFixed(0)}",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            SizedBox(width: 5),
                            Text(
                              "${prixFinal.toStringAsFixed(0)} MRU",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ] else ...[
                            Text(
                              "${produit.prix} MRU",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class TopProductsPage extends StatelessWidget {
  final int userId;
  const TopProductsPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController(userId));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Les plus recommandés",
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Obx(() => _buildProductGrid(controller.topProduits, controller)),
    );
  }

  Widget _buildProductGrid(RxList<Produit> produits, HomeController controller) {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      itemCount: produits.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 2,
      ),
      itemBuilder: (context, index) {
        final produit = produits[index];
        return _buildProductItem(produit, controller);
      },
    );
  }

  Widget _buildProductItem(Produit produit, HomeController controller) {
    double prixFinal = produit.prix * (1 - (produit.reduction / 100));

    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Stack(
              children: [
                GestureDetector(
                  onTap: () {
                    Get.to(() => ProductDetails(
                      loggedInUserId: userId,
                      productId: produit.id,
                    ));
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: AspectRatio(
                      aspectRatio: 3 / 4,
                      child: Image.network(
                        "https://louly.pythonanywhere.com/" + produit.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(Icons.broken_image, size: 100),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 10,
                  child: ElevatedButton(
                    onPressed: () => controller.toggleFavorite(produit.id),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.all(1),
                      shape: CircleBorder(),
                      backgroundColor: Colors.white,
                    ),
                    child: Icon(Icons.favorite, color: Colors.red,size: 30,),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  produit.nom,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.star, color: Colors.yellow, size: 16),
                    Text('(${produit.note})'),
                    SizedBox(width: 6),
                    Icon(Icons.person, size: 16),
                    Text('${produit.nb}'),
                  ],
                ),
                Row(
                  children: [
                    if (produit.reduction > 0) ...[
                      Text(
                        "${produit.prix.toStringAsFixed(0)}",
                        style: TextStyle(
                          decoration: TextDecoration.lineThrough,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 5),
                      Text(
                        "${prixFinal.toStringAsFixed(0)} MRU",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ] else ...[
                      Text(
                        "${produit.prix} MRU",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class RecentProductsPage extends StatelessWidget {
  final int userId;
  const RecentProductsPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController(userId));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Produits récents",
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Obx(() => _buildProductGrid(controller.recentProduits, controller)),
    );
  }

  Widget _buildProductGrid(RxList<Produit> produits, HomeController controller) {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      itemCount: produits.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 2,
      ),
      itemBuilder: (context, index) {
        final produit = produits[index];
        return _buildProductItem(produit, controller);
      },
    );
  }

  Widget _buildProductItem(Produit produit, HomeController controller) {
    double prixFinal = produit.prix * (1 - (produit.reduction / 100));

    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Stack(
              children: [
                GestureDetector(
                  onTap: () {
                    Get.to(() => ProductDetails(
                      loggedInUserId: userId,
                      productId: produit.id,
                    ));
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: AspectRatio(
                      aspectRatio: 3 / 4,
                      child: Image.network(
                        "https://louly.pythonanywhere.com/" + produit.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(Icons.broken_image, size: 100),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 10,
                  child: ElevatedButton(
                    onPressed: () => controller.toggleFavorite(produit.id),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.all(1),
                      shape: CircleBorder(),
                      backgroundColor: Colors.white,
                    ),
                    child: Icon(Icons.favorite, color: Colors.red,size: 30,),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  produit.nom,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.star, color: Colors.yellow, size: 16),
                    Text('(${produit.note})'),
                    SizedBox(width: 6),
                    Icon(Icons.person, size: 16),
                    Text('${produit.nb}'),
                  ],
                ),
                Row(
                  children: [
                    if (produit.reduction > 0) ...[
                      Text(
                        "${produit.prix.toStringAsFixed(0)}",
                        style: TextStyle(
                          decoration: TextDecoration.lineThrough,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 5),
                      Text(
                        "${prixFinal.toStringAsFixed(0)} MRU",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ] else ...[
                      Text(
                        "${produit.prix} MRU",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class CategoryPage extends StatelessWidget {
  final int userId;
  final String categorie;

  const CategoryPage({
    super.key,
    required this.categorie,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CategoryController());
    controller.initialize(categorie, userId);

    return Scaffold(
      appBar: AppBar(title: Text("Catégories"), centerTitle: true),
      body: Obx(() => controller.isLoading.value
          ? Center(child: CircularProgressIndicator(color: Colors.black,))
          : SingleChildScrollView(
        child: Column(
          children: [
            Row(
              children: [
                SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: controller.choisitImageEtC,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    textStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(color: Colors.black, width: 1),
                    ),
                  ),
                  icon: Icon(Icons.image_search, color: Colors.black),
                  label: Text("Rechercher par image"),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFilterChips(
                    'Couleur',
                    controller.colors,
                    controller.selectedColor,
                    controller.updateColorFilter,
                  ),
                  _buildFilterChips(
                    'Genre',
                    controller.genres,
                    controller.selectedGenre,
                    controller.updateGenreFilter,
                  ),
                  _buildFilterChips(
                    'Âge',
                    controller.ages,
                    controller.selectedAge,
                    controller.updateAgeFilter,
                  ),
                ],
              ),
            ),
            Obx(() => GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
              itemCount: controller.filteredProduits.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.62,
                crossAxisSpacing: 2,
              ),
              itemBuilder: (context, index) {
                final produit = controller.filteredProduits[index];
                double prixFinal = produit.prix * (1 - (produit.reduction / 100));

                return Container(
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            GestureDetector(
                              onTap: () {
                                Get.to(() => ProductDetails(
                                  loggedInUserId: userId,
                                  productId: produit.id,
                                ));
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: AspectRatio(
                                  aspectRatio: 3 / 4,
                                  child: Image.network(
                                    "https://louly.pythonanywhere.com/${produit.image}",
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        Icon(Icons.broken_image, size: 100),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              top: 10,
                              child: ElevatedButton(
                                onPressed: () => controller.favorite(produit.id),
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.all(1),
                                  shape: CircleBorder(),
                                  backgroundColor: Colors.white,
                                ),
                                child: Icon(Icons.favorite, color: Colors.red, size: 30),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              produit.nom,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.star, color: Colors.yellow, size: 16),
                                Text('(${produit.note})'),
                                SizedBox(width: 6),
                                Icon(Icons.person, size: 16),
                                Text('${produit.nb}'),
                              ],
                            ),
                            Row(
                              children: [
                                if (produit.reduction > 0) ...[
                                  Text(
                                    "${produit.prix.toStringAsFixed(0)}",
                                    style: TextStyle(
                                      decoration: TextDecoration.lineThrough,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    "${prixFinal.toStringAsFixed(0)} MRU",
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ] else ...[
                                  Text(
                                    "${produit.prix} MRU",
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );

              },
            )),
          ],
        ),
      )),
    );
  }

  Widget _buildFilterChips(
      String title,
      List<String> options,
      RxString selected,
      void Function(String) onSelected,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Obx(() => Row(
            children: options.map((option) {
              final isSelected = selected.value == option;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: ChoiceChip(
                  label: Text(option),
                  selected: isSelected,
                  selectedColor: Colors.blue[200]!,
                  onSelected: (_) => onSelected(option),
                  side: BorderSide(color: Colors.grey[600]!),
                ),
              );
            }).toList(),
          )),
        ),
        SizedBox(height: 10),
      ],
    );
  }
}
class Favorite extends StatelessWidget {
  final int userId;

  const Favorite({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FavoriteController(userId: userId));

    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          child: Obx(() => GridView.builder(
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
            itemCount: controller.favoriteProduits.length,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.62,
              crossAxisSpacing: 2,
            ),
            itemBuilder: (context, index) {
              final produit = controller.favoriteProduits[index];
              double prixFinal =
                  produit.prix * (1 - (produit.reduction / 100));
              return Container(
                margin: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey,
                      offset: Offset(-3, 5),
                      blurRadius: 5,
                    ),
                  ],
                  border: Border.all(color: Colors.grey, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          GestureDetector(
                            onTap: () {
                              Get.to(() => ProductDetails(
                                loggedInUserId: userId,
                                productId: produit.id,
                              ));
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: AspectRatio(
                                aspectRatio: 3 / 4,
                                child: Image.network(
                                  "https://louly.pythonanywhere.com/" + produit.image,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (_, __, ___) =>
                                      Icon(Icons.broken_image, size: 100),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            top: 10,
                            child: ElevatedButton(
                              onPressed: () => controller.toggleFavorite(produit.id),
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.all(1),
                                shape: CircleBorder(),
                                backgroundColor: Colors.white,
                              ),
                              child: Icon(Icons.favorite, color: Colors.red,size: 30,),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            produit.nom,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Row(
                            children: [
                              Icon(Icons.star, color: Colors.yellow, size: 16),
                              Text('(${produit.note})'),
                              SizedBox(width: 6),
                              Icon(Icons.person, size: 16),
                              Text('${produit.nb}'),
                            ],
                          ),
                          Row(
                            children: [
                              SizedBox(width: 5),
                              ...(produit.reduction > 0
                                  ? [
                                Text(
                                  "${produit.prix.toStringAsFixed(0)}",
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    decoration:
                                    TextDecoration.lineThrough,
                                  ),
                                ),
                                SizedBox(width:5),
                                Text(
                                  "${prixFinal.toStringAsFixed(0)} MRU",
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ]
                                  : [
                                Text(
                                  "${produit.prix} MRU",
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ]),
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          )),
        ),
      ),
    );
  }
}