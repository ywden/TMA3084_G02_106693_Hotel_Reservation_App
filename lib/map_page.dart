import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:free_map/free_map.dart';
import 'package:geolocator/geolocator.dart';

import 'nearest_hotel.dart';

class Hotel {
  const Hotel(this.name, this.lat, this.lng);
  final String name;
  final double lat;
  final double lng;
}

// FCSIT, from the Lesson 10 lab.
const _fcsit = LatLng(1.46829, 110.42905);

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  late final MapController _map;
  List<Hotel> _hotels = [];
  LatLng? _me;

  @override
  void initState() {
    super.initState();
    _map = MapController();
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _say(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Returns the position, or null after showing a message.
  Future<Position?> _getPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      _say('Location is turned off. Please turn on GPS and try again.');
      return null;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _say('Location permission denied. Allow location access in '
          'settings to find the nearest hotel.');
      return null;
    }
    return Geolocator.getCurrentPosition();
  }

  Future<void> _locateMe() async {
    final p = await _getPosition();
    if (p == null || !mounted) return;
    final here = LatLng(p.latitude, p.longitude);
    setState(() => _me = here);
    _map.move(here, 16);
  }

  Future<void> _nearestHotel() async {
    if (_hotels.isEmpty) {
      _say('No hotels found yet.');
      return;
    }
    final p = await _getPosition();
    if (p == null || !mounted) return;
    Hotel? best;
    var bestDistance = double.infinity;
    for (final h in _hotels) {
      final d = Geolocator.distanceBetween(
          p.latitude, p.longitude, h.lat, h.lng);
      if (d < bestDistance) {
        bestDistance = d;
        best = h;
      }
    }
    setState(() => _me = LatLng(p.latitude, p.longitude));
    _map.move(LatLng(best!.lat, best.lng), 15);
    _say('Nearest hotel: ${best.name} '
        '(${formatDistance(bestDistance)} away)');
  }

  @override
  Widget build(BuildContext context) {
    final key = dotenv.env['MAPTILER_KEY'] ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Hotels near you')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('hotels').snapshots(),
        builder: (context, snapshot) {
          final hotels = <Hotel>[];
          for (final doc in snapshot.data?.docs ?? const []) {
            final d = doc.data();
            final lat = d['latitude'];
            final lng = d['longitude'];
            if (lat is num && lng is num) {
              hotels.add(Hotel(
                  (d['name'] ?? 'Hotel') as String,
                  lat.toDouble(),
                  lng.toDouble()));
            }
          }
          _hotels = hotels;

          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: const MapOptions(
                  initialCenter: _fcsit,
                  initialZoom: 15,
                  minZoom: 10,
                  maxZoom: 20,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg'
                        '?key=$key',
                    userAgentPackageName: 'com.example.hotel_reservation_app',
                  ),
                  MarkerLayer(
                    rotate: true,
                    markers: [
                      for (final h in hotels)
                        Marker(
                          point: LatLng(h.lat, h.lng),
                          width: 44,
                          height: 44,
                          child: Tooltip(
                            message: h.name,
                            triggerMode: TooltipTriggerMode.tap,
                            child: const Icon(Icons.location_pin,
                                color: Colors.red, size: 40),
                          ),
                        ),
                      if (_me != null)
                        Marker(
                          point: _me!,
                          width: 40,
                          height: 40,
                          child: const Icon(Icons.my_location,
                              color: Colors.blue, size: 32),
                        ),
                    ],
                  ),
                ],
              ),
              Positioned(
                left: 12,
                top: 12,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Tooltip(
                      message: 'Move the map back to FCSIT',
                      child: ElevatedButton.icon(
                        onPressed: () => _map.move(_fcsit, 15),
                        icon: const Icon(Icons.school),
                        label: const Text('FCSIT'),
                      ),
                    ),
                    Tooltip(
                      message: 'Show where you are using GPS',
                      child: ElevatedButton.icon(
                        onPressed: _locateMe,
                        icon: const Icon(Icons.my_location),
                        label: const Text('Locate me'),
                      ),
                    ),
                    Tooltip(
                      message: 'Find the hotel closest to you',
                      child: ElevatedButton.icon(
                        onPressed: _nearestHotel,
                        icon: const Icon(Icons.hotel),
                        label: const Text('Nearest hotel'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
