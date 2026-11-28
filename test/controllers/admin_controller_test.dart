import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:campus_navigator/controllers/admin_controller.dart';
import 'package:campus_navigator/repositories/campus_repository.dart';
import 'package:campus_navigator/repositories/mock_campus_repository.dart';

void main() {
  group('AdminController Tests', () {
    late AdminController adminController;
    late CampusRepository repository;

    setUp(() {
      Get.testMode = true;
      repository = MockCampusRepository();
      Get.put<CampusRepository>(repository);

      adminController = AdminController();
      Get.put(adminController);
    });

    tearDown(() {
      Get.delete<AdminController>();
      Get.delete<CampusRepository>();
    });

    test('loadSections fetches sections from repository', () async {
      await adminController.loadSections();
      expect(adminController.sections.isNotEmpty, true);
      // The mock repo has 5 official sections by default
      expect(adminController.sections.length, 5);
    });

    test('deleteSection removes section and clears selected locations if it was selected', () async {
      await adminController.loadSections();
      final sectionIdToDelete = adminController.sections.first.id;

      // Select it first to test the cascade clear
      await adminController.loadLocationsForSection(sectionIdToDelete);
      expect(adminController.selectedSectionId.value, sectionIdToDelete);

      await adminController.deleteSection(sectionIdToDelete);

      expect(adminController.sections.any((s) => s.id == sectionIdToDelete), false);
      expect(adminController.selectedSectionId.value, '');
      expect(adminController.locations.isEmpty, true);
    });
  });
}
