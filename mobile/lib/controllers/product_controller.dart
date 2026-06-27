import 'package:get/get.dart';
import '../api_service.dart';
import 'package:flutter/material.dart';

class ProductController extends GetxController {
  var productList = <Map<String, dynamic>>[].obs;
  var isLoadingAllProducts = true.obs;
  var errorMessageAllProducts = ''.obs;

  var selectedProduct = Rx<Map<String, dynamic>?>(null);
  var isLoadingProductDetails = true.obs;
  var errorMessageProductDetails = ''.obs;

  var selectedQuantity = 1.obs;

  @override
  void onInit() {
    super.onInit();
  }

  void resetSelectedQuantity() {
    selectedQuantity.value = 1;
  }

  void incrementQuantity(int maxQuantity) {
    if (selectedQuantity.value < maxQuantity) {
      selectedQuantity.value++;
    } else {
      Get.snackbar(
        'Stock atteint',
        'La quantité maximale disponible ($maxQuantity) est atteinte.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void decrementQuantity() {
    if (selectedQuantity.value > 1) {
      selectedQuantity.value--;
    }
  }

  Future<void> fetchAllProducts() async {
    try {
      isLoadingAllProducts(true);
      errorMessageAllProducts('');
      final products = await ApiService.fetchAllProducts();
      productList.assignAll(products);
    } catch (e) {
      errorMessageAllProducts(e.toString());
    } finally {
      isLoadingAllProducts(false);
    }
  }

  Future<void> fetchProductDetails(int productId, int userId) async {
    try {
      isLoadingProductDetails(true);
      errorMessageProductDetails('');
      selectedProduct.value = null;
      resetSelectedQuantity();
      final product = await ApiService.fetchProductDetails(productId, userId);
      selectedProduct.value = product;
    } catch (e) {
      errorMessageProductDetails(e.toString());
    } finally {
      isLoadingProductDetails(false);
    }
  }

  Future<void> toggleFavoriteStatus(int productId, int userId) async {
    if (selectedProduct.value != null && selectedProduct.value!['id'] == productId) {
      final originalStatus = selectedProduct.value!['is_favorite'] ?? false;

      selectedProduct.update((val) {
        if (val != null) val['is_favorite'] = !originalStatus;
      });

      try {
        final newStatus = await ApiService.toggleFavorite(productId, userId);
        selectedProduct.update((val) {
          if (val != null) val['is_favorite'] = newStatus;
        });
        Get.snackbar(
          'Favoris',
          newStatus ? 'Produit ajouté aux favoris !' : 'Produit retiré des favoris.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } catch (e) {
        selectedProduct.update((val) {
          if (val != null) val['is_favorite'] = originalStatus;
        });
        Get.snackbar(
          'Erreur Favoris',
          'Impossible de mettre à jour : ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  Future<void> addToCart(int productId, int userId) async {
    if (selectedProduct.value == null) return;

    try {
      bool success = await ApiService.addToCart(productId, userId, selectedQuantity.value);
      if (success) {
        Get.snackbar(
          'Panier',
          'Produit ajouté au panier !',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Erreur Panier',
        'Erreur : ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
