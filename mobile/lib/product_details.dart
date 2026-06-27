import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/product_controller.dart';
import '../api_service.dart';
import 'reviews_page.dart';
import 'styled_container.dart';

class ProductDetails extends StatefulWidget {
  final int productId;
  final int loggedInUserId;

  const ProductDetails({super.key, required this.productId, required this.loggedInUserId});

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> with SingleTickerProviderStateMixin {
  final ProductController productController = Get.put(ProductController());
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;
  int _currentImageIndex = 0;


  @override
  void initState() {
    super.initState();

    productController.fetchProductDetails(widget.productId, widget.loggedInUserId);

    _glowController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 1.0, end: 8.0).animate(
        CurvedAnimation(parent: _glowController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  String _formatPrice(dynamic price) {
    final numberFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'MRU', decimalDigits: 0);
    if (price is String) {
      return numberFormat.format(double.tryParse(price) ?? 0.0);
    } else if (price is num) {
      return numberFormat.format(price);
    }
    return 'N/A';
  }

  Widget _buildImageZoomDialog(BuildContext context, String imageUrl) {

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: InteractiveViewer(
        minScale: 0.5,
        maxScale: 4.0,
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black.withOpacity(0.8),
            child: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'Touchez l\'écran pour fermer',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.7,
                      child: Hero(
                        tag: imageUrl,
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                    (loadingProgress.expectedTotalBytes ?? 1)
                                    : null,
                                color: Colors.white,
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) =>
                          const Center(child: Icon(Icons.broken_image, color: Colors.white, size: 50)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String? value) {

    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label ', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyLarge!)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Obx(() => Text(productController.selectedProduct.value?['nom'] ?? 'Détails')),

      ),
      body: Obx(() {
        if (productController.isLoadingProductDetails.value && productController.selectedProduct.value == null) {
          return const Center(child: CircularProgressIndicator(color: Colors.black));
        }
        if (productController.errorMessageProductDetails.value.isNotEmpty && productController.selectedProduct.value == null) {
          return Center(
            child: StyledContainer(
              backgroundColor: Colors.red.shade50,
              borderColor: Colors.red.shade200,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Erreur: ${productController.errorMessageProductDetails.value}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
          );
        }
        if (productController.selectedProduct.value == null) {
          return const Center(child: Text('Aucune donnée produit à afficher.'));
        }

        final product = productController.selectedProduct.value!;
        final List<dynamic> productImages = product['images'] as List<dynamic>? ?? [];
        bool isFavorite = product['is_favorite'] ?? false;

        bool hasDiscount = product['discount'] != null;
        String displayPrice = _formatPrice(product['prix']);
        String? originalPriceStrikethrough;
        String? discountPercentageText;

        if (hasDiscount) {
          originalPriceStrikethrough = displayPrice;
          displayPrice = _formatPrice(product['discount']['discounted_price']);
          final percentage = product['discount']['percentage'];
          if (percentage != null) {
            discountPercentageText = "-${NumberFormat.decimalPercentPattern(decimalDigits: 0).format(percentage / 100)}";
          }
        }
        int maxQuantity = product['quantite_disponible'] ?? 1;
        double? averageRating = (product['average_rating'] as num?)?.toDouble();
        int reviewCount = product['review_count'] as int? ?? 0;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (productImages.isNotEmpty)
                Container(
                  height: 350,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.0),

                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.0),
                    child: AnimatedBuilder(
                      animation: _glowAnimation,
                      builder: (context, child) {
                        return Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.0),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blueAccent.withOpacity(0.3),
                                blurRadius: _glowAnimation.value,
                                spreadRadius: _glowAnimation.value / 4,
                              ),
                            ],
                          ),
                          child: child,
                        );
                      },
                      child: PageView.builder(
                        itemCount: productImages.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentImageIndex = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          final imageInfo = productImages[index];
                          final imageUrl = ApiService.getProductImageUrl(imageInfo['url_image']);
                          return GestureDetector(
                            onTap: () => showDialog(
                              context: context,
                              builder: (_) => _buildImageZoomDialog(context, imageUrl),
                            ),
                            child: Hero(
                              tag: imageUrl,
                              child: Stack(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      image: DecorationImage(
                                        image: NetworkImage(imageUrl),
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.6),
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Icon(Icons.zoom_in, size: 18, color: Colors.white),
                                          SizedBox(width: 4),
                                          Text(
                                            'Zoomer',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 250,
                  child: StyledContainer(
                    backgroundColor: Colors.grey.shade200,
                    child: const Center(child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey)),
                  ),
                ),

              if (productImages.length > 1)
                Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 15),
                  height: 10,
                  child: Center(
                    child: ListView.builder(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      itemCount: productImages.length,
                      itemBuilder: (context, index) {
                        return Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _currentImageIndex == index
                                ? Colors.blue
                                : Colors.grey.shade300,
                          ),
                        );
                      },
                    ),
                  ),
                ),

              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      product['nom'] ?? 'Nom du produit indisponible',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 28),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.redAccent : Colors.grey,
                      size: 30,
                    ),
                    onPressed: () => productController.toggleFavoriteStatus(widget.productId, widget.loggedInUserId),
                  ),
                ],
              ),

              if (reviewCount > 0 && averageRating != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        '${averageRating.toStringAsFixed(1)} ($reviewCount avis)',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                )
              else if (reviewCount == 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Text(
                    'Aucun avis pour le moment',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                  ),
                ),
              const SizedBox(height: 8),

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    displayPrice,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: hasDiscount ? Colors.redAccent : Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                  if (hasDiscount && originalPriceStrikethrough != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: Text(
                        originalPriceStrikethrough,
                        style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  if (hasDiscount && discountPercentageText != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 12.0),
                      child: StyledContainer(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                        backgroundColor: Colors.green.shade600,
                        borderRadius: 4.0,
                        child: Text(
                          discountPercentageText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              Text('Description', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                product['description'] ?? 'Aucune description disponible.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),

              _buildDetailRow('Catégorie:', product['categorie']),
              _buildDetailRow('Couleur:', product['couleur']),
              _buildDetailRow('Taille:', product['taille']),
              _buildDetailRow('Genre:', product['genre']),
              _buildDetailRow('Âge cible:', product['age']),
              const SizedBox(height: 16),

              Text('Vendu par', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              _buildDetailRow('Nom:', product['nom_vendeur']),
              _buildDetailRow('Téléphone:', product['telephone_vendeur']),
              const SizedBox(height: 20),

              Row(
                children: <Widget>[
                  Text('Quantité:', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(width: 10),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => productController.decrementQuantity(),
                  ),
                  Obx(() => Text('${productController.selectedQuantity.value}', style: Theme.of(context).textTheme.titleMedium)),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => productController.incrementQuantity(maxQuantity),
                  ),
                  const Spacer(),
                  Text('Stock: $maxQuantity', style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.shopping_cart_outlined,color: Colors.white),
                  label: const Text('Ajouter au Panier'),
                  onPressed: maxQuantity > 0 ? () => productController.addToCart(widget.productId, widget.loggedInUserId) : null,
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
                ),
              ),
              if (maxQuantity == 0)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Center(
                    child: Text(
                      "Produit épuisé",
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    if (product['latitude'] != 0 && product['longitude'] != 0) {
                      Get.to(() => CarteVendeurPage(
                        latitude: product['latitude'],
                        longitude: product['longitude'],
                        nomVendeur: "Vendeur de ${product['nom']}",
                      ));
                    } else {
                      Get.snackbar(
                        'Information',
                        'Localisation du vendeur non disponible.',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.redAccent,
                        colorText: Colors.white,
                        borderRadius: 10,
                        margin: const EdgeInsets.all(15),
                        duration: const Duration(seconds: 3),
                        isDismissible: true,
                        forwardAnimationCurve: Curves.easeOutBack,
                      );
                    }
                  },
                  icon: const Icon(Icons.location_on, color: Colors.blue, size: 25),
                  label: const Text(
                    "Voir la localisation du vendeur",
                    style: TextStyle(fontSize: 16, color: Colors.blue),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.blue),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10,),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.reviews_outlined,color: Colors.white,),
                  label: const Text('Voir les Avis'),
                  onPressed: () {
                    Get.to(() => ReviewsPage(
                      productId: widget.productId,
                      loggedInUserId: widget.loggedInUserId,
                    ));
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 125,
                      vertical: 14,
                    ),
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      }),
    );
  }
}

class CarteVendeurPage extends StatelessWidget {
  final double latitude;
  final double longitude;
  final String nomVendeur;

  const CarteVendeurPage({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.nomVendeur,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Localisation du vendeur"),
        centerTitle: true,
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(latitude, longitude),
          initialZoom: 15.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.app',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: LatLng(latitude, longitude),
                width: 60,
                height: 60,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Text(
                        nomVendeur,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 30,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nomVendeur,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.grey, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          "Lat: ${latitude.toStringAsFixed(4)}, Lng: ${longitude.toStringAsFixed(4)}",
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}