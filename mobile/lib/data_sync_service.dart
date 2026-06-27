import 'dart:convert';
import 'package:http/http.dart' as http;
import 'local_db.dart';
import 'models/Models.dart';

class DataSyncService {
  static Future<void> syncAllDataFromServer() async {
    final response = await http.get(Uri.parse("https://louly.pythonanywhere.com/api/all_data"));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      for (var u in data['utilisateurs']) {
        await LocalDB.insertUtilisateur(Utilisateur.fromMap(u));
      }

      for (var p in data['produits']) {
        await LocalDB.insertProduit(Produit.fromMap(p));
      }

      for (var r in data['reviews']) {
        await LocalDB.insertReview(Review.fromMap(r));
      }


    } else {
      throw Exception("Échec de synchronisation: ${response.statusCode}");
    }
  }
}