import 'package:first/controllers/Sign_up_Controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

class MapPickerPage extends StatelessWidget {
  final controller = Get.find<SignUpController>();

  @override
  Widget build(BuildContext context) {
    LatLng defaultCenter = LatLng(18.079, -15.965);

    return Scaffold(
      appBar: AppBar(title: Text("Choisir l'emplacement")),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: defaultCenter,
          initialZoom: 13.0,
          onTap: (tapPosition, point) {
            controller.setPosition(point.latitude, point.longitude);
          },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.app',
          ),
          Obx(() {
            if (controller.latitude.value == 0.0 &&
                controller.longitude.value == 0.0) {
              return MarkerLayer(markers: []);
            }
            return MarkerLayer(
              markers: [
                Marker(
                  point: LatLng(controller.latitude.value, controller.longitude.value),
                  width: 40,
                  height: 40,
                  child: Icon(Icons.location_on, color: Colors.red, size: 40),
                ),
              ],
            );
          }),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.back(),
        child: Icon(Icons.check),
      ),
    );
  }
}
