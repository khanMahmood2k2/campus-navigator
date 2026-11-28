import 'package:get/get.dart';
import '../models/campus_location.dart';
import '../models/campus_section.dart';
import '../models/route_waypoint.dart';
import '../repositories/campus_repository.dart';

class AdminController extends GetxController {
  final CampusRepository _repository = Get.find<CampusRepository>();

  // State
  final RxList<CampusSection> sections = <CampusSection>[].obs;
  final RxList<CampusLocation> locations = <CampusLocation>[].obs;
  final RxList<RouteWaypoint> waypoints = <RouteWaypoint>[].obs;

  final RxBool isLoading = false.obs;
  final RxString selectedSectionId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadSections();
  }

  // --- Sections ---
  Future<void> loadSections() async {
    isLoading.value = true;
    try {
      final data = await _repository.getSections();
      sections.assignAll(data);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addSection(String name) async {
    final newSection = CampusSection(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
    );
    await _repository.addSection(newSection);
    await loadSections();
  }

  Future<void> updateSection(CampusSection section) async {
    await _repository.updateSection(section);
    await loadSections();
  }

  Future<void> deleteSection(String id) async {
    await _repository.deleteSection(id);
    await loadSections();
    if (selectedSectionId.value == id) {
      selectedSectionId.value = '';
      locations.clear();
    }
  }

  // --- Locations ---
  void selectSection(String sectionId) {
    loadLocationsForSection(sectionId);
  }

  Future<void> loadLocationsForSection(String sectionId) async {
    selectedSectionId.value = sectionId;
    isLoading.value = true;
    try {
      final data = await _repository.getLocations(sectionId: sectionId);
      locations.assignAll(data);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addLocation(CampusLocation location) async {
    await _repository.addLocation(location);
    if (selectedSectionId.value == location.sectionId) {
      await loadLocationsForSection(location.sectionId);
    }
  }

  Future<void> updateLocation(CampusLocation location) async {
    await _repository.updateLocation(location);
    if (selectedSectionId.value == location.sectionId) {
      await loadLocationsForSection(location.sectionId);
    }
  }

  Future<void> deleteLocation(String id) async {
    await _repository.deleteLocation(id);
    if (selectedSectionId.isNotEmpty) {
      await loadLocationsForSection(selectedSectionId.value);
    }
  }

  // --- Waypoints ---
  Future<void> loadWaypointsForLocation(String locationId) async {
    isLoading.value = true;
    try {
      final data = await _repository.getRouteWaypoints(locationId);
      waypoints.assignAll(data);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveRouteForLocation(String locationId, List<RouteWaypoint> newWaypoints) async {
    isLoading.value = true;
    try {
      final existing = await _repository.getRouteWaypoints(locationId);
      for (var wp in existing) {
        await _repository.deleteWaypoint(wp.id);
      }
      for (var wp in newWaypoints) {
        await _repository.addWaypoint(wp);
      }
      final updated = await _repository.getRouteWaypoints(locationId);
      waypoints.assignAll(updated);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addWaypoint(RouteWaypoint waypoint) async {
    await _repository.addWaypoint(waypoint);
    await loadWaypointsForLocation(waypoint.destinationLocationId);
  }

  Future<void> deleteWaypoint(String waypointId, String locationId) async {
    await _repository.deleteWaypoint(waypointId);
    await loadWaypointsForLocation(locationId);
  }
}
