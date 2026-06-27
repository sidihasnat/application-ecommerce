import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/review_controller.dart';
import 'styled_container.dart';

class ReviewsPage extends StatelessWidget {
  final int productId;
  final int loggedInUserId;

  final ReviewController reviewController = Get.put(ReviewController());

  ReviewsPage({
    required this.productId,
    required this.loggedInUserId,
    Key? key,
  }) : super(key: key) {

    reviewController.resetForm();
    reviewController.fetchReviews(productId);
  }

  String _formatReviewDate(String? dateString) {
    if (dateString == null) return 'Date inconnue';
    try {

      DateTime date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy, HH:mm', 'fr_FR').format(date);
    } catch (e) {

      print("Erreur de formatage de date pour: $dateString - $e");
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Avis Clients'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            StyledContainer(
              borderRadius: 12.0,
              shadowOpacity: 0.15,
              shadowBlur: 6.0,
              shadowOffset: const Offset(0, 3),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Laissez votre avis',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < reviewController.currentRating.value ? Icons.star : Icons.star_border,
                          color: Colors.amber, size: 30,
                        ),
                        onPressed: () => reviewController.currentRating.value = index + 1,
                      );
                    }),
                  )),
                  const SizedBox(height: 12),
                  StyledContainer(
                    backgroundColor: Colors.grey.shade100,
                    borderRadius: 8.0,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: TextField(
                      controller: reviewController.commentController,
                      decoration: InputDecoration(
                        hintText: 'Écrivez votre commentaire ici...',
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey, width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(() => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: reviewController.isSubmitting.value
                          ? null
                          : () => reviewController.submitReview(
                        productId: productId,
                        userId: loggedInUserId,
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 50,
                          vertical: 14,
                        ),
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(color: Colors.black, width: 1),
                      ),
                      child: reviewController.isSubmitting.value
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('PUBLIER L\'AVIS'),
                    ),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 24),


            Text('Tous les avis',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: Obx(() {
                if (reviewController.isLoading.value && reviewController.reviews.isEmpty) {
                  return const Center(child: CircularProgressIndicator(color: Colors.black));
                }
                if (reviewController.errorMessage.value.isNotEmpty && reviewController.reviews.isEmpty) {
                  return Center(child: Text('Erreur: ${reviewController.errorMessage.value}', style: const TextStyle(color: Colors.red)));
                }
                if (reviewController.reviews.isEmpty) {
                  return const Center(child: Text('Aucun avis pour ce produit pour le moment.'));
                }

                return ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: reviewController.reviews.length,
                  itemBuilder: (BuildContext context, int index) {
                    final review = reviewController.reviews[index];
                    final String userName = review['utilisateur_nom'] ?? 'Anonyme';
                    final int rating = review['note'] ?? 0;
                    final String comment = review['commentaire'] ?? '';
                    final String date = _formatReviewDate(review['date']);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: StyledContainer(
                        borderRadius: 8.0,
                        shadowOpacity: 0.08,
                        shadowBlur: 4.0,
                        shadowOffset: const Offset(0, 2),
                        backgroundColor: Colors.grey.shade50,
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(userName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(date,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: List.generate(5, (i) => Icon(
                                i < rating ? Icons.star : Icons.star_border,
                                color: Colors.amber,
                                size: 18,
                              )),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              comment,
                              style: const TextStyle(
                                color: Colors.black87,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}