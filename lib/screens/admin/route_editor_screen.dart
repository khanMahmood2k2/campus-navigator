import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../theme/app_colors.dart';
import '../../controllers/admin_controller.dart';
import '../../controllers/navigation_controller.dart';
import '../../models/campus_location.dart';
import '../../models/route_waypoint.dart';
import '../../config/mapbox_config.dart';

class RouteEditorScreen extends StatefulWidget {
  final CampusLocation location;
  const RouteEditorScreen({super.key, required this.location});

  @override
  State<RouteEditorScreen> createState() => _RouteEditorScreenState();
}

class _RouteEditorScreenState extends State<RouteEditorScreen> {
  final AdminController controller = Get.find<AdminController>();
  final List<RouteWaypoint> _draftPoints = [];
  final MapController _mapController = MapController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExistingRoute();
  }

  Future<void> _loadExistingRoute() async {
    try {
      await controller.loadWaypointsForLocation(widget.location.id);
      if (mounted) {
        setState(() {
          _draftPoints.clear();
          _draftPoints.addAll(controller.waypoints);
        });
      }
    } catch (e) {
      debugPrint('Error loading existing route: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _addPoint(LatLng point) {
    setState(() {
      _draftPoints.add(RouteWaypoint(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        destinationLocationId: widget.location.id,
        sequenceIndex: _draftPoints.length,
        latitude: point.latitude,
        longitude: point.longitude,
        instruction: 'Waypoint ${_draftPoints.length + 1}',
      ));
    });
  }

  void _removePoint(int index) {
    setState(() {
      _draftPoints.removeAt(index);
      // Re-index
      for (int i = 0; i < _draftPoints.length; i++) {
        _draftPoints[i] = _draftPoints[i].copyWith(sequenceIndex: i);
      }
    });
  }

  Future<void> _saveRoute() async {
    if (_draftPoints.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add at least one point to save.')));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await controller.saveRouteForLocation(widget.location.id, _draftPoints);

      if (Get.isRegistered<NavigationController>()) {
        await Get.find<NavigationController>().selectLocation(widget.location);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Route saved successfully.')));
        Get.back();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving route: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _clearDraft() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Draft?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('This will clear all points currently on the map. It will not delete the saved route until you press Save.'),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
            onPressed: () => Get.back(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.text)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger, minimumSize: const Size(88, 48)),
            onPressed: () {
              setState(() => _draftPoints.clear());
              Get.back();
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final destLatLng = LatLng(widget.location.latitude, widget.location.longitude);
    final allPoints = [..._draftPoints.map((p) => LatLng(p.latitude, p.longitude)), destLatLng];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Route'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              'Destination: ${widget.location.name}',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  flex: 5,
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: destLatLng,
                      initialZoom: 17,
                      onTap: (tapPosition, point) => _addPoint(point),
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
                            strokeWidth: 4.0,
                          ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          // Waypoints
                          ..._draftPoints.asMap().entries.map((e) => Marker(
                            point: LatLng(e.value.latitude, e.value.longitude),
                            width: 24,
                            height: 24,
                            child: Container(
                              decoration: const BoxDecoration(color: AppColors.route, shape: BoxShape.circle),
                              child: Center(child: Text('${e.key + 1}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                            ),
                          )),
                          // Destination
                          Marker(
                            point: destLatLng,
                            width: 32,
                            height: 32,
                            child: const Icon(Icons.location_on, color: AppColors.danger, size: 32),
                          ),
                        ],
                      ),
                      // Simple OSM Attribution
                      const Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: EdgeInsets.all(4.0),
                          child: Text('© Mapbox © OpenStreetMap', style: TextStyle(fontSize: 10, backgroundColor: Colors.white70)),
                        ),
                      )
                    ],
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Route Points', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.text)),
                              Wrap(
                                spacing: 8,
                                children: [
                                  TextButton(
                                    style: TextButton.styleFrom(minimumSize: const Size(48, 48), padding: const EdgeInsets.symmetric(horizontal: 12)),
                                    onPressed: _clearDraft,
                                    child: const Text('Clear', style: TextStyle(color: AppColors.danger)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        Expanded(
                          child: _draftPoints.isEmpty
                            ? const Center(child: Text('Tap on the map to add route waypoints leading to the destination.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)))
                            : ListView.separated(
                                itemCount: _draftPoints.length,
                                separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.border),
                                itemBuilder: (context, index) {
                                  final wp = _draftPoints[index];
                                  return ListTile(
                                    leading: CircleAvatar(
                                      radius: 12,
                                      backgroundColor: AppColors.route,
                                      child: Text('${index + 1}', style: const TextStyle(fontSize: 12, color: Colors.white)),
                                    ),
                                    title: Text(wp.instruction, style: const TextStyle(fontSize: 14)),
                                    subtitle: Text('${wp.latitude.toStringAsFixed(6)}, ${wp.longitude.toStringAsFixed(6)}', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.close, color: AppColors.danger, size: 20),
                                      onPressed: () => _removePoint(index),
                                    ),
                                  );
                                },
                              ),
                        ),
                        SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: FilledButton(
                              onPressed: _saveRoute,
                              child: const Text('Save Route'),
                            ),
                          ),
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
