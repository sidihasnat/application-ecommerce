import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../api_service.dart';

class ReviewController extends GetxController {
  var reviews = <Map<String, dynamic>>[].obs;
  var isLoading = true.obs;
  var isSubmitting = false.obs;
  var errorMessage = ''.obs;

  final commentController = TextEditingController();
  var currentRating = 0.obs;

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }

  void resetForm() {
    commentController.clear();
    currentRating.value = 0;
  }

  Future<void> fetchReviews(int productId) async {
    try {
      isLoading(true);
      errorMessage('');
      final fetchedReviews = await ApiService.fetchReviews(productId);
      reviews.assignAll(List<Map<String, dynamic>>.from(fetchedReviews));
    } catch (e) {
      errorMessage(e.toString());
      Get.snackbar(
        'Erreur Réseau',
        'Impossible de charger les avis: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    } finally {
      isLoading(false);
    }
  }

  Future<void> submitReview({
    required int productId,
    required int userId,
  }) async {
    if (currentRating.value == 0) {
      Get.snackbar(
        'Avis Incomplet',
        'Veuillez sélectionner une note (nombre d\'étoiles).',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }
    if (commentController.text.trim().isEmpty) {
      Get.snackbar(
        'Avis Incomplet',
        'Veuillez écrire un commentaire.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isSubmitting(true);
      errorMessage('');
      await ApiService.postReview(
        productId,
        userId,
        currentRating.value,
        commentController.text.trim(),
      );

      resetForm();
      await fetchReviews(productId);

      Get.snackbar(
        'Avis Envoyé',
        'Votre avis a été publié avec succès !',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      errorMessage(e.toString());
      Get.snackbar(
        'Erreur de Publication',
        'Impossible de publier l\'avis: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    } finally {
      isSubmitting(false);
    }
  }
}
