import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../controllers/admin_controller.dart';
import '../../controllers/auth_controller.dart';
import 'admin_locations_screen.dart';

class AdminSectionsScreen extends GetView<AdminController> {
  const AdminSectionsScreen({super.key});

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
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.admin_panel_settings, size: 20, color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text('Admin Home'),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.find<AuthController>().logout(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.sections.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  const Text('Sections', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.text)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(12)),
                    child: Text('${controller.sections.length}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.muted)),
                  )
                ],
              ),
            ),

            Expanded(
              child: controller.sections.isEmpty
                ? _buildEmptyState(context)
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: controller.sections.length,
                    itemBuilder: (context, index) {
                      final section = controller.sections[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            controller.selectSection(section.id);
                            Get.to(() => AdminLocationsScreen(section: section));
                          },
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
                                  child: Text(
                                    section.name,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert, color: AppColors.muted),
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showSectionDialog(context, section.id, section.name);
                                    } else if (value == 'delete') {
                                      _confirmDelete(context, section.id, section.name);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(value: 'edit', child: Text('Rename')),
                                    const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppColors.danger))),
                                  ],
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

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: FilledButton(
                  onPressed: () => _showSectionDialog(context, null, null),
                  child: const Text('Add Section'),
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
          const Icon(Icons.folder_off_outlined, size: 48, color: AppColors.border),
          const SizedBox(height: 16),
          const Text('No sections yet.', style: TextStyle(fontSize: 16, color: AppColors.muted)),
        ],
      ),
    );
  }

  void _showSectionDialog(BuildContext context, String? id, String? currentName) {
    final nameCtrl = TextEditingController(text: currentName ?? '');
    final isEditing = id != null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Rename Section' : 'Add Section', style: const TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Section Name', hintText: 'e.g. Lecture Rooms'),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(88, 48)),
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isNotEmpty) {
                if (isEditing) {
                  final section = controller.sections.firstWhere((s) => s.id == id);
                  controller.updateSection(section.copyWith(name: name));
                } else {
                  controller.addSection(name);
                }
                Get.back();
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Section?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete "$name"? All locations and routes inside it will also be deleted.'),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
            onPressed: () => Get.back(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.text)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger, minimumSize: const Size(88, 48)),
            onPressed: () {
              controller.deleteSection(id);
              Get.back();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
