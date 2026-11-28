import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_colors.dart';
import '../../config/mapbox_config.dart';
import '../../controllers/navigation_controller.dart';
import 'ar_camera_guidance_screen.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final NavigationController controller = Get.find<NavigationController>();
  final MapController _mapController = MapController();

  LatLng? _currentDeviceLocation;
  StreamSubscription<Position>? _positionStreamSubscription;

  @override
  void initState() {
    super.initState();
    _startLiveLocationTracking();
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }

  Future<void> _startLiveLocationTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    // Get immediate initial position
    try {
      final initialPos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: Duration(seconds: 5)),
      );
      if (mounted) {
        setState(() {
          _currentDeviceLocation = LatLng(initialPos.latitude, initialPos.longitude);
        });
      }
    } catch (_) {}

    // Listen to real-time GPS stream
    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 2, // Update every 2 meters
      ),
    ).listen((Position position) {
      if (mounted) {
        setState(() {
          _currentDeviceLocation = LatLng(position.latitude, position.longitude);
        });
      }
    });
  }

  void _centerOnUserLocation() {
    if (_currentDeviceLocation != null) {
      _mapController.move(_currentDeviceLocation!, 17.5);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Centered map on your current location'),
          duration: Duration(seconds: 1),
        ),
      );
    } else {
      _useCurrentLocationGPS();
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = controller.selectedLocation.value;
    if (location == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Navigate')),
        body: const Center(child: Text('No location selected.')),
      );
    }

    final destLatLng = LatLng(location.latitude, location.longitude);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Navigate'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.camera_alt_rounded, size: 16),
              label: const Text('AR View', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              onPressed: () {
                Get.to(() => ArCameraGuidanceScreen(location: location));
              },
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              'Route to ${location.name}',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
      body: Obx(() {
        final steps = controller.routeSteps;
        final allPoints = [
          ...?(_currentDeviceLocation == null ? null : [_currentDeviceLocation!]),
          ...steps.map((p) => LatLng(p.latitude, p.longitude)),
          destLatLng
        ];

        // Calculate total distance (Haversine)
        double totalMeters = 0;
        final Distance distance = const Distance();
        for (int i = 0; i < allPoints.length - 1; i++) {
          totalMeters += distance.as(LengthUnit.Meter, allPoints[i], allPoints[i + 1]);
        }
        final minutes = (totalMeters / (1.3 * 60)).ceil(); // ~1.3 m/s walking speed

        return Column(
          children: [
            // Map Portion (55-65% height)
            Expanded(
              flex: 6,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _currentDeviceLocation ?? allPoints.first,
                      initialZoom: 17,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: MapboxConfig.streetsStyleUrl,
                        tileDimension: 512,
                        zoomOffset: -1,
                        userAgentPackageName: 'com.example.campus_navigator',
                      ),
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: allPoints,
                            color: AppColors.route,
                            strokeWidth: 5.0,
                          ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          // 🔵 Real Device GPS Location Marker (Pulsing Blue Dot)
                          if (_currentDeviceLocation != null)
                            Marker(
                              point: _currentDeviceLocation!,
                              width: 40,
                              height: 40,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withValues(alpha: 0.25),
                                      shape: BoxShape.circle,
                                    ),
                                  ).animate(onPlay: (c) => c.repeat()).scale(begin: const Offset(0.7, 0.7), end: const Offset(1.2, 1.2)).fadeOut(),
                                  Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1976D2),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 2.5),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 6,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Start Marker (Teal)
                          Marker(
                            point: steps.isNotEmpty ? LatLng(steps.first.latitude, steps.first.longitude) : destLatLng,
                            width: 28,
                            height: 28,
                            child: Container(
                              decoration: const BoxDecoration(color: AppColors.secondary, shape: BoxShape.circle),
                              child: const Icon(Icons.navigation, color: Colors.white, size: 16),
                            ),
                          ),
                          // Intermediate Waypoints
                          ...steps.asMap().entries.skip(1).map((e) => Marker(
                            point: LatLng(e.value.latitude, e.value.longitude),
                            width: 20,
                            height: 20,
                            child: Container(
                              decoration: const BoxDecoration(color: AppColors.route, shape: BoxShape.circle),
                              child: Center(child: Text('${e.key + 1}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                            ),
                          )),
                          // Destination Marker (Red)
                          Marker(
                            point: destLatLng,
                            width: 32,
                            height: 32,
                            child: const Icon(Icons.location_on, color: AppColors.danger, size: 32),
                          ),
                        ],
                      ),
                      const Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: EdgeInsets.all(4.0),
                          child: Text('© Mapbox © OpenStreetMap', style: TextStyle(fontSize: 10, backgroundColor: Colors.white70)),
                        ),
                      )
                    ],
                  ),

                  // Summary Banner
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Card(
                      color: AppColors.surface,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: Row(
                          children: [
                            const Icon(Icons.directions_walk, color: AppColors.secondary),
                            const SizedBox(width: 8),
                            Text(
                              '${totalMeters.toStringAsFixed(0)} m • ~$minutes min walk',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _currentDeviceLocation != null ? AppColors.softGreen : AppColors.border,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _currentDeviceLocation != null ? 'Live GPS' : 'Demo route',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _currentDeviceLocation != null ? AppColors.secondary : AppColors.muted),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Floating "My Location" Button
                  Positioned(
                    bottom: 16,
                    right: 16,
                    child: FloatingActionButton.small(
                      heroTag: 'my_location_btn',
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.primary,
                      onPressed: _centerOnUserLocation,
                      child: const Icon(Icons.my_location),
                    ),
                  ),
                ],
              ),
            ),

            // Directions Panel
            Expanded(
              flex: 4,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Route to ${location.name}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.text),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(minimumSize: const Size(48, 36)),
                            onPressed: () => _showStartPointDialog(context),
                            icon: const Icon(Icons.tune, size: 16),
                            label: const Text('Start Point', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: steps.length + 1,
                        separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.border),
                        itemBuilder: (context, index) {
                          if (index == steps.length) {
                            // Arrival Step
                            return ListTile(
                              leading: const CircleAvatar(
                                radius: 12,
                                backgroundColor: AppColors.danger,
                                child: Icon(Icons.place, size: 14, color: Colors.white),
                              ),
                              title: Text('Arrive at ${location.name}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              subtitle: Text(
                                [location.buildingFloor, location.roomCode].where((e) => e.isNotEmpty).join(' • '),
                                style: const TextStyle(fontSize: 12, color: AppColors.muted),
                              ),
                            );
                          }

                          final step = steps[index];
                          return ListTile(
                            leading: CircleAvatar(
                              radius: 12,
                              backgroundColor: index == 0 ? AppColors.secondary : AppColors.route,
                              child: Text('${index + 1}', style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                            title: Text(step.instruction, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  void _showStartPointDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Choose Start Point', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.my_location, color: AppColors.route),
                title: const Text('Use Current Device GPS Location'),
                subtitle: Text(_currentDeviceLocation != null
                    ? '${_currentDeviceLocation!.latitude.toStringAsFixed(4)}, ${_currentDeviceLocation!.longitude.toStringAsFixed(4)}'
                    : 'Fetching GPS signal...'),
                onTap: () {
                  Get.back();
                  _useCurrentLocationGPS();
                },
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined, color: AppColors.secondary),
                title: const Text('Saved Route Start (Default)'),
                onTap: () {
                  controller.setStartPoint('Saved Route Start');
                  Get.back();
                },
              ),
              ListTile(
                leading: const Icon(Icons.pin_drop_outlined, color: AppColors.muted),
                title: const Text('Simulated Start (Main Gate)'),
                onTap: () {
                  controller.setStartPoint('Main Gate');
                  Get.back();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _useCurrentLocationGPS() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location services are disabled.')));
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location permissions are denied.')));
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location permissions are permanently denied.')));
      return;
    }

    try {
      Position? pos = await Geolocator.getLastKnownPosition();
      pos ??= await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      final userLatLng = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _currentDeviceLocation = userLatLng;
      });
      _mapController.move(userLatLng, 17.5);
      controller.setStartPoint('Current GPS Location');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Map updated to Current Device GPS Location.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to get GPS fix: $e')));
    }
  }
}
