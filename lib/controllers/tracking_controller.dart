import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_map/flutter_map.dart';

class TrackingController {
  LatLng? currentLatLng;
  late BuildContext _context;
  late void Function(void Function()) _setState;

  void init(BuildContext context, void Function(void Function()) setState) {
    _context = context;
    _setState = setState;

    currentLatLng = LatLng(-7.9302, 112.5898);

    listenRealtimeLocation();
  }

  void listenRealtimeLocation() {
    final db = FirebaseDatabase.instance;

    // Listen latitude
    db.ref('/sentryHelmet/gps/latitude').onValue.listen((event) {
      final lat = (event.snapshot.value is num)
          ? (event.snapshot.value as num).toDouble()
          : double.tryParse(event.snapshot.value?.toString() ?? '');
      if (lat != null) {
        _setState(() {
          currentLatLng = LatLng(
            lat,
            currentLatLng?.longitude ?? 112.5898,
          );
        });
      }
    });

    // Listen longitude
    db.ref('/sentryHelmet/gps/longitude').onValue.listen((event) {
      final lng = (event.snapshot.value is num)
          ? (event.snapshot.value as num).toDouble()
          : double.tryParse(event.snapshot.value?.toString() ?? '');
      if (lng != null) {
        _setState(() {
          currentLatLng = LatLng(
            currentLatLng?.latitude ?? -7.9302,
            lng,
          );
        });
      }
    });
  }

  void refreshLocation() {
    listenRealtimeLocation();
    ScaffoldMessenger.of(_context).showSnackBar(
      const SnackBar(content: Text('Location refreshed!')),
    );
  }

  void centerToCurrent(MapController mapController) {
    if (currentLatLng == null) return;
    mapController.move(currentLatLng!, 16);
  }
}
