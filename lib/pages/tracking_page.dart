import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/tracking_controller.dart';

class TrackingPage extends StatefulWidget {
  const TrackingPage({Key? key}) : super(key: key);

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  final TrackingController _controller = TrackingController();
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _controller.init(context, setState);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF211C26),
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: const Color(0xFF211C26),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('GPS Tracking'),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
      ),
      body: Stack(
        children: [
          /// MAP
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              center:
                  _controller.currentLatLng ?? const LatLng(-7.9302, 112.5898),
              zoom: 16,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c'],
              ),
              MarkerLayer(
                markers: [
                  if (_controller.currentLatLng != null)
                    Marker(
                      point: _controller.currentLatLng!,
                      width: 80,
                      height: 80,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_pin,
                            color: Color(0xFFE74C3C),
                            size: 40,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'You are here',
                              style: TextStyle(
                                color: Color(0xFFE74C3C),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),

          /// TOMBOL ZOOM (+ / -)
          Positioned(
            right: 16,
            bottom: 300,
            child: Column(
              children: [
                _SquareButton(
                  child: const Text(
                    '+',
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                  onTap: () {
                    final center = _mapController.center;
                    final zoom = _mapController.zoom + 1;
                    _mapController.move(center, zoom);
                  },
                ),
                const SizedBox(height: 8),
                _SquareButton(
                  child: const Text(
                    '-',
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                  onTap: () {
                    final center = _mapController.center;
                    final zoom = _mapController.zoom - 1;
                    _mapController.move(center, zoom);
                  },
                ),
              ],
            ),
          ),

          /// FAB VERTIKAL KANAN (REFRESH + CENTER)
          Positioned(
            right: 16,
            bottom: 150,
            child: Column(
              children: [
                // Refresh
                Material(
                  color: const Color(0xFFE74C3C),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: _controller.refreshLocation,
                    borderRadius: BorderRadius.circular(16),
                    child: const SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(Icons.refresh, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Center / My Location
                Material(
                  color: const Color(0xFF2D2536),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => _controller.centerToCurrent(_mapController),
                    borderRadius: BorderRadius.circular(16),
                    child: const SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(Icons.my_location, color: Color(0xFFE74C3C)),
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// PANEL BAWAH
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2D2536),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.location_on, color: Color(0xFFE74C3C)),
                      SizedBox(width: 8),
                      Text(
                        'Current Location',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Spacer(),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Latitude
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Latitude',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _controller.currentLatLng?.latitude.toStringAsFixed(
                                  6,
                                ) ??
                                '-',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      // Longitude
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Longitude',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _controller.currentLatLng?.longitude
                                    .toStringAsFixed(6) ??
                                '-',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol kotak kecil (dipakai untuk zoom + / -)
class _SquareButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;

  const _SquareButton({Key? key, required this.child, required this.onTap})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF2D2536),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(width: 48, height: 48, child: Center(child: child)),
      ),
    );
  }
}
