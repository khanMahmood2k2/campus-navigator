import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../controllers/navigation_controller.dart';
import '../../controllers/auth_controller.dart';
import 'visitor_locations_screen.dart';
import 'search_screen.dart';

class VisitorHomeScreen extends GetView<NavigationController> {
  const VisitorHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(4),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.map, size: 20, color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text('Campus Navigator'),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.find<AuthController>().logout(), // Return to S01
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Compact Search
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                controller.clearSearch();
                Get.to(() => const SearchScreen());
              },
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: AppColors.muted),
                    SizedBox(width: 12),
                    Text('Search for a room or facility...', style: TextStyle(color: AppColors.muted, fontSize: 14)),
                  ],
                ),
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Browse Sections', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.text)),
          ),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.sections.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.sections.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.category_outlined, size: 48, color: AppColors.border),
                      const SizedBox(height: 16),
                      const Text('No sections available yet.', style: TextStyle(fontSize: 16, color: AppColors.muted)),
                      const SizedBox(height: 8),
                      TextButton(
                        style: TextButton.styleFrom(minimumSize: const Size(88, 48)),
                        onPressed: controller.loadInitialData,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              // Responsive Two-Column Grid
              return GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 250,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.3,
                ),
                itemCount: controller.sections.length,
                itemBuilder: (context, index) {
                  final section = controller.sections[index];
                  final bgColor = AppColors.getSectionBgColor(section.name);
                  final fgColor = AppColors.getSectionFgColor(section.name);
                  final icon = AppColors.getSectionIcon(section.name);

                  return Card(
                    color: bgColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        controller.selectSection(section.id);
                        Get.to(() => VisitorLocationsScreen(section: section));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(icon, size: 28, color: fgColor),
                            const SizedBox(height: 12),
                            Text(
                              section.name,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: fgColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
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
