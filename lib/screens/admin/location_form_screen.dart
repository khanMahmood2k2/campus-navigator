import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../theme/app_colors.dart';
import '../../controllers/admin_controller.dart';
import '../../config/mapbox_config.dart';
import '../../models/campus_location.dart';
import 'route_editor_screen.dart';

class LocationFormScreen extends StatefulWidget {
  final String sectionId;
  final CampusLocation? location;

  const LocationFormScreen({super.key, required this.sectionId, this.location});

  @override
  State<LocationFormScreen> createState() => _LocationFormScreenState();
}

class _LocationFormScreenState extends State<LocationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _roomCtrl = TextEditingController();
  final _buildingCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();

  final AdminController controller = Get.find<AdminController>();
  bool get isEditing => widget.location != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _nameCtrl.text = widget.location!.name;
      _roomCtrl.text = widget.location!.roomCode;
      _buildingCtrl.text = widget.location!.buildingFloor;
      _descCtrl.text = widget.location!.description;
      _latCtrl.text = widget.location!.latitude.toString();
      _lngCtrl.text = widget.location!.longitude.toString();
    } else {
      // Default to COMSATS Wah coordinates if new
      _latCtrl.text = '33.7715';
      _lngCtrl.text = '72.8252';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roomCtrl.dispose();
    _buildingCtrl.dispose();
    _descCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickLocationOnMap() async {
    final currentLat = double.tryParse(_latCtrl.text.trim()) ?? 33.7715;
    final currentLng = double.tryParse(_lngCtrl.text.trim()) ?? 72.8252;

    final selectedPoint = await showDialog<LatLng>(
      context: context,
      builder: (context) => _D04MapPicker(initialPoint: LatLng(currentLat, currentLng)),
    );

    if (selectedPoint != null) {
      setState(() {
        _latCtrl.text = selectedPoint.latitude.toStringAsFixed(6);
        _lngCtrl.text = selectedPoint.longitude.toStringAsFixed(6);
      });
    }
  }

  Future<void> _save({bool proceedToRoute = false}) async {
    if (!_formKey.currentState!.validate()) return;

    final newLat = double.parse(_latCtrl.text.trim());
    final newLng = double.parse(_lngCtrl.text.trim());

    if (isEditing && (newLat != widget.location!.latitude || newLng != widget.location!.longitude)) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Coordinates Changed', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text('Changing coordinates removes the saved route. Add a new route after saving.'),
          actions: [
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel', style: TextStyle(color: AppColors.text)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(88, 48)),
              onPressed: () => Get.back(result: true),
              child: const Text('Confirm'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    final newLoc = CampusLocation(
      id: widget.location?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      sectionId: widget.sectionId,
      name: _nameCtrl.text.trim(),
      roomCode: _roomCtrl.text.trim(),
      buildingFloor: _buildingCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      latitude: newLat,
      longitude: newLng,
    );

    if (isEditing) {
      await controller.updateLocation(newLoc);
    } else {
      await controller.addLocation(newLoc);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEditing ? 'Location updated' : 'Location added')));
      if (proceedToRoute) {
        Get.off(() => RouteEditorScreen(location: newLoc));
      } else {
        Get.back();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Location' : 'Add Location'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            const Text('Location Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.text)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Location Name', hintText: 'e.g. SE Lab'),
              validator: (v) => v!.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _buildingCtrl,
              decoration: const InputDecoration(labelText: 'Building/Floor', hintText: 'e.g. Academic Block, 1st Floor'),
              validator: (v) => v!.trim().isEmpty && _roomCtrl.text.trim().isEmpty ? 'At least Building or Room is required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _roomCtrl,
              decoration: const InputDecoration(labelText: 'Room Number/Code', hintText: 'e.g. CS-101'),
              validator: (v) => v!.trim().isEmpty && _descCtrl.text.trim().isEmpty ? 'At least Room or Description is required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description', hintText: 'Additional details or faculty info...'),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Coordinates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.text)),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(120, 36), padding: const EdgeInsets.symmetric(horizontal: 12)),
                  onPressed: _pickLocationOnMap,
                  icon: const Icon(Icons.map_outlined, size: 16),
                  label: const Text('Pick on Map', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _latCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    decoration: const InputDecoration(labelText: 'Latitude', hintText: 'e.g. 33.7715'),
                    validator: (v) {
                      final val = double.tryParse(v ?? '');
                      if (val == null) return 'Invalid';
                      if (val < -90 || val > 90) return 'Must be between -90 and 90';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _lngCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    decoration: const InputDecoration(labelText: 'Longitude', hintText: 'e.g. 72.8252'),
                    validator: (v) {
                      final val = double.tryParse(v ?? '');
                      if (val == null) return 'Invalid';
                      if (val < -180 || val > 180) return 'Must be between -180 and 180';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => _save(proceedToRoute: false),
              child: const Text('Save Location'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => _save(proceedToRoute: true),
              child: Text(isEditing ? 'Save & Manage Route' : 'Save & Add Route'),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}

class _D04MapPicker extends StatefulWidget {
  final LatLng initialPoint;
  const _D04MapPicker({required this.initialPoint});

  @override
  State<_D04MapPicker> createState() => _D04MapPickerState();
}

class _D04MapPickerState extends State<_D04MapPicker> {
  late LatLng _selectedPoint;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _selectedPoint = widget.initialPoint;
  }

  Future<void> _fetchGPSLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location services are disabled on your device.')),
          );
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location permission denied.')),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permission permanently denied in device settings.')),
          );
        }
        return;
      }

      // Try last known position first for instant response
      Position? pos = await Geolocator.getLastKnownPosition();
      pos ??= await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final gpsPoint = LatLng(pos.latitude, pos.longitude);
      if (mounted) {
        setState(() {
          _selectedPoint = gpsPoint;
        });
        _mapController.move(gpsPoint, 17.5);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pin centered on current GPS location.')),
        );
      }
    } catch (e) {
      debugPrint('GPS fetch notice: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not get GPS fix. Tap on map to set pin.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBar(
            title: const Text('Pick Location on Map', style: TextStyle(fontSize: 18)),
            automaticallyImplyLeading: false,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
            actions: [
              IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
            ],
          ),
          SizedBox(
            height: 360,
            child: Stack(
              children: [
                // Campus Grid Painter background (so map area is styled if offline/loading)
                Container(
                  color: const Color(0xFFE8ECEF),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _GridPainter(),
                  ),
                ),
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selectedPoint,
                    initialZoom: 17,
                    onTap: (tapPosition, point) {
                      setState(() => _selectedPoint = point);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: MapboxConfig.streetsStyleUrl,
                      tileDimension: 512,
                      zoomOffset: -1,
                      userAgentPackageName: 'com.example.campus_navigator',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _selectedPoint,
                          width: 36,
                          height: 36,
                          child: const Icon(Icons.location_on, color: AppColors.danger, size: 36),
                        ),
                      ],
                    ),
                  ],
                ),
                // Helper badge
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.touch_app_outlined, size: 16, color: AppColors.primary),
                          SizedBox(width: 6),
                          Text(
                            'Tap map to set pin location',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.text),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Floating My Location GPS Button
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: FloatingActionButton.small(
                    heroTag: 'picker_gps_btn',
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.primary,
                    onPressed: _fetchGPSLocation,
                    child: const Icon(Icons.my_location),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_selectedPoint.latitude.toStringAsFixed(6)}, ${_selectedPoint.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
                  onPressed: () => Get.back(),
                  child: const Text('Cancel', style: TextStyle(color: AppColors.text)),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(120, 48)),
                  onPressed: () => Get.back(result: _selectedPoint),
                  child: const Text('Use Location'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD0D7DE)
      ..strokeWidth = 1.0;

    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
