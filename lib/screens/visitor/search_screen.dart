import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../controllers/navigation_controller.dart';
import 'location_details_screen.dart';

class SearchScreen extends GetView<NavigationController> {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Campus'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Obx(() => TextField(
              autofocus: true,
              controller: controller.searchController,
              decoration: InputDecoration(
                hintText: 'Search for a room, teacher or facility...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: controller.searchQuery.value.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: controller.clearSearch,
                    )
                  : null,
              ),
              onChanged: controller.updateSearchQuery,
            )),
          ),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.searchResults.isEmpty) {
                if (controller.searchQuery.value.isEmpty) {
                  return const Center(
                    child: Text('Search across all campus locations.', style: TextStyle(color: AppColors.muted)),
                  );
                }
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.search_off, size: 48, color: AppColors.border),
                      const SizedBox(height: 16),
                      const Text('No locations found.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text('Try a different search.', style: TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 16),
                      TextButton(
                        style: TextButton.styleFrom(minimumSize: const Size(88, 48)),
                        onPressed: controller.clearSearch,
                        child: const Text('Clear Search'),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: controller.searchResults.length,
                itemBuilder: (context, index) {
                  final loc = controller.searchResults[index];
                  // If we had a fast section lookup, we'd show it here.
                  final sectionName = controller.sections.firstWhereOrNull((s) => s.id == loc.sectionId)?.name ?? 'Unknown Section';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () {
                        // Dismiss keyboard
                        FocusScope.of(context).unfocus();
                        controller.selectLocation(loc);
                        Get.to(() => LocationDetailsScreen(location: loc, sectionName: sectionName));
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
                                color: AppColors.getSectionBgColor(sectionName),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(AppColors.getSectionIcon(sectionName), color: AppColors.getSectionFgColor(sectionName), size: 20),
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
                                  Text(sectionName, style: const TextStyle(fontSize: 12, color: AppColors.primary)),
                                ],
                              ),
                            ),
                            const Icon(Icons.place, color: AppColors.muted),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
