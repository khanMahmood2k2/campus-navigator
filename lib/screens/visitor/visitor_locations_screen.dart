import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../controllers/navigation_controller.dart';
import '../../models/campus_section.dart';
import 'location_details_screen.dart';
import 'search_screen.dart';

class VisitorLocationsScreen extends GetView<NavigationController> {
  final CampusSection section;
  const VisitorLocationsScreen({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is filtered for this exact section
    if (controller.selectedSectionId.value != section.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.selectSection(section.id);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(section.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              controller.clearSearch();
              controller.selectSection(section.id);
              Get.to(() => const SearchScreen());
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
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
                    child: Text('${controller.searchResults.length}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.muted)),
                  ),
                ],
              ),
            ),

            Expanded(
              child: controller.searchResults.isEmpty
                ? _buildEmptyState(context)
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: controller.searchResults.length,
                    itemBuilder: (context, index) {
                      final loc = controller.searchResults[index];
                      final locSection = controller.sections.firstWhereOrNull((s) => s.id == loc.sectionId);
                      final locSectionName = locSection?.name ?? section.name;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: () {
                            controller.selectLocation(loc);
                            Get.to(() => LocationDetailsScreen(location: loc, sectionName: locSectionName));
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.getSectionBgColor(locSectionName),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(AppColors.getSectionIcon(locSectionName), color: AppColors.getSectionFgColor(locSectionName), size: 20),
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
                                const Icon(Icons.chevron_right, color: AppColors.muted),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off_outlined, size: 48, color: AppColors.border),
            const SizedBox(height: 16),
            const Text('No locations in this section.', style: TextStyle(fontSize: 16, color: AppColors.muted)),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                Get.back(); // Back to Browse Sections
              },
              child: const Text('Browse Sections'),
            ),
          ],
        ),
      ),
    );
  }
}
