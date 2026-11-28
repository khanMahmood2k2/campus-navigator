import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../controllers/admin_controller.dart';
import '../../models/campus_section.dart';
import 'location_form_screen.dart';
import 'route_editor_screen.dart';

class AdminLocationsScreen extends GetView<AdminController> {
  final CampusSection section;
  const AdminLocationsScreen({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    // Ensure locations are loaded for this section
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.selectedSectionId.value != section.id) {
        controller.loadLocationsForSection(section.id);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(section.name),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.locations.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  const Text('Locations', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.text)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(12)),
                    child: Text('${controller.locations.length}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.muted)),
                  ),
                  const Spacer(),
                  // Optional search could go here
                ],
              ),
            ),

            Expanded(
              child: controller.locations.isEmpty
                ? _buildEmptyState(context)
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: controller.locations.length,
                    itemBuilder: (context, index) {
                      final loc = controller.locations[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () => Get.to(() => LocationFormScreen(sectionId: section.id, location: loc)),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.getSectionBgColor(section.name),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(AppColors.getSectionIcon(section.name), color: AppColors.getSectionFgColor(section.name), size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(loc.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                      if (loc.buildingFloor.isNotEmpty || loc.roomCode.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4.0),
                                          child: Text(
                                            [loc.buildingFloor, loc.roomCode].where((e) => e.isNotEmpty).join(' • '),
                                            style: const TextStyle(fontSize: 13, color: AppColors.muted),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert, color: AppColors.muted),
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      Get.to(() => LocationFormScreen(sectionId: section.id, location: loc));
                                    } else if (value == 'route') {
                                      Get.to(() => RouteEditorScreen(location: loc));
                                    } else if (value == 'delete') {
                                      _confirmDelete(context, loc.id, loc.name);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                                    const PopupMenuItem(value: 'route', child: Text('Manage Route')),
                                    const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppColors.danger))),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: FilledButton(
                  onPressed: () => Get.to(() => LocationFormScreen(sectionId: section.id)),
                  child: const Text('Add Location'),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_off_outlined, size: 48, color: AppColors.border),
          const SizedBox(height: 16),
          const Text('No locations in this section.', style: TextStyle(fontSize: 16, color: AppColors.muted)),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Location?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete "$name"? Saved routes will also be deleted.'),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
            onPressed: () => Get.back(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.text)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger, minimumSize: const Size(88, 48)),
            onPressed: () {
              controller.deleteLocation(id);
              Get.back();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
