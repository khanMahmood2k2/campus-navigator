import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../controllers/navigation_controller.dart';
import '../../models/campus_location.dart';
import 'navigation_screen.dart';
import 'ar_camera_guidance_screen.dart';

class LocationDetailsScreen extends GetView<NavigationController> {
  final CampusLocation location;
  final String sectionName;

  const LocationDetailsScreen({
    super.key,
    required this.location,
    required this.sectionName,
  });

  @override
  Widget build(BuildContext context) {
    // Fetch waypoints when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.selectLocation(location);
    });

    final actualSection = controller.sections.firstWhereOrNull((s) => s.id == location.sectionId);
    final displaySectionName = actualSection?.name ?? sectionName;

    final bgColor = AppColors.getSectionBgColor(displaySectionName);
    final fgColor = AppColors.getSectionFgColor(displaySectionName);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // White rounded details panel
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location.name,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.text),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        displaySectionName,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: fgColor),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: AppColors.border, height: 1),
                    const SizedBox(height: 16),

                    _DetailRow(icon: Icons.apartment_outlined, label: 'Building/Floor', value: location.buildingFloor),
                    _DetailRow(icon: Icons.meeting_room_outlined, label: 'Room', value: location.roomCode),
                    _DetailRow(icon: Icons.description_outlined, label: 'Description', value: location.description),

                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.pin_drop_outlined, size: 16, color: AppColors.muted),
                        const SizedBox(width: 8),
                        Text(
                          '${location.latitude}, ${location.longitude}',
                          style: const TextStyle(fontSize: 12, color: AppColors.muted, fontFamily: 'monospace'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Route status
            Obx(() {
              final routeCount = controller.routeSteps.length;
              final hasRoute = routeCount > 0;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    hasRoute ? '$routeCount waypoints saved' : 'No route has been saved for this location yet.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(height: 16),

                  // Start Navigation
                  FilledButton(
                    onPressed: hasRoute ? () {
                      controller.startNavigation();
                      Get.to(() => const NavigationScreen());
                    } : null,
                    child: const Text('Start Navigation'),
                  ),

                  const SizedBox(height: 10),

                  // View Route on Map
                  OutlinedButton(
                    onPressed: hasRoute ? () {
                      controller.startNavigation();
                      Get.to(() => const NavigationScreen());
                    } : null,
                    child: const Text('View Route on Map'),
                  ),

                  const SizedBox(height: 10),

                  // Camera-Based Guidance (AR) Button
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: hasRoute ? () {
                      controller.startNavigation();
                      Get.to(() => ArCameraGuidanceScreen(location: location));
                    } : null,
                    icon: const Icon(Icons.camera_alt_rounded, size: 20),
                    label: const Text('Camera-Based Guidance (AR)'),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    if (value.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.muted),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}
