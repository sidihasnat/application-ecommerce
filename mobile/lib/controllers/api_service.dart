import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'dart:async';

class ApiService {

  static const String _baseIp = 'louly.pythonanywhere.com';

  static const String _apiBaseUrl = 'http://$_baseIp/api';
  static const String _serverBaseUrl = 'http://$_baseIp';

  static String getProductImageUrl(String imagePathFromDb) {

    return '$_serverBaseUrl/$imagePathFromDb'.replaceAll(r'\', '/');
  }

  static Future<List<Map<String, dynamic>>> fetchAllProducts() async {
    final Uri url = Uri.parse('$_apiBaseUrl/products');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        if (response.body.isEmpty) return [];
        List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body.map((dynamic item) => item as Map<String, dynamic>).toList();
      } else {
        throw Exception('Erreur serveur (${response.statusCode})');
      }
    } on SocketException {
      throw Exception('Pas de connexion ou serveur inaccessible.');
    } on TimeoutException {
      throw Exception('Le serveur a mis trop de temps à répondre.');
    } catch (e) {
      throw Exception('Erreur inattendue: ${e.toString()}');
    }
  }

  static Future<Map<String, dynamic>> fetchProductDetails(int productId, int userId) async {
    final Uri url = Uri.parse('$_apiBaseUrl/product/$productId?user_id=$userId');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        if (response.body.isEmpty) throw Exception('Réponse vide du serveur');
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else if (response.statusCode == 404) {
        throw Exception('Produit non trouvé (ID: $productId)');
      } else {
        throw Exception('Erreur serveur (${response.statusCode})');
      }
    } on SocketException catch (e){
      print('Erreur SocketException : ${e.message}');
      throw Exception('Pas de connexion ou serveur inaccessible.');
    } on TimeoutException {
      throw Exception('Le serveur a mis trop de temps à répondre.');
    } catch (e) {
      throw Exception('Erreur inattendue: ${e.toString()}');
    }
  }

  static Future<bool> toggleFavorite(int productId, int userId) async {
    final Uri url = Uri.parse('$_apiBaseUrl/product/$productId/favorite');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'user_id': userId}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(utf8.decode(response.bodyBytes));
        return responseData['is_favorite'] as bool? ?? false;
      } else {
        final errorBody = jsonDecode(utf8.decode(response.bodyBytes));
        throw Exception(errorBody['error'] ?? 'Erreur inconnue (${response.statusCode})');
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<bool> addToCart(int productId, int userId, int quantity) async {
    final Uri url = Uri.parse('$_apiBaseUrl/product/$productId/cart');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'user_id': userId, 'quantite': quantity}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        return true;
      } else {
        final errorBody = jsonDecode(utf8.decode(response.bodyBytes));
        throw Exception(errorBody['error'] ?? 'Erreur inconnue (${response.statusCode})');
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<List<dynamic>> fetchReviews(int productId) async {
    final Uri url = Uri.parse('$_apiBaseUrl/product/$productId/reviews');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        if (response.body.isEmpty) return [];
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception('Erreur serveur (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Erreur lors de la récupération des avis: ${e.toString()}');
    }
  }

  static Future<Map<String, dynamic>> postReview(
      int productId, int userId, int rating, String comment) async {
    final Uri url = Uri.parse('$_apiBaseUrl/product/$productId/reviews');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'user_id': userId,
          'note': rating,
          'commentaire': comment,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        final errorBody = jsonDecode(utf8.decode(response.bodyBytes));
        throw Exception(errorBody['error'] ?? 'Erreur inconnue (${response.statusCode})');
      }
    } catch (e) {
      rethrow;
    }
  }}
