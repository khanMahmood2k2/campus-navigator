import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../models/campus_location.dart';
import '../models/campus_section.dart';
import '../models/route_waypoint.dart';
import '../repositories/campus_repository.dart';
import '../services/mapbox_service.dart';

class NavigationController extends GetxController {
  final CampusRepository _repository = Get.find<CampusRepository>();

  // State
  final RxList<CampusSection> sections = <CampusSection>[].obs;
  final RxList<CampusLocation> searchResults = <CampusLocation>[].obs;
  final Rx<CampusLocation?> selectedLocation = Rx<CampusLocation?>(null);
  final RxList<RouteWaypoint> routeSteps = <RouteWaypoint>[].obs;
  final RxInt currentStepIndex = 0.obs;

  final RxBool isLoading = false.obs;
  final RxBool isRouting = false.obs;

  // Filtering & Start Point State
  final searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxString selectedSectionId = ''.obs;
  final RxString selectedStartPoint = 'Current Location'.obs;

  final List<String> availableStartPoints = [
    'Current Location',
    'Main Gate',
    'Parking Lot A',
    'Library Entrance'
  ];

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    isLoading.value = true;
    try {
      final sectionsData = await _repository.getSections();
      sections.assignAll(sectionsData);
      await filterLocations();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> filterLocations() async {
    isLoading.value = true;
    try {
      final results = await _repository.getLocations(
        sectionId: selectedSectionId.value.isEmpty ? null : selectedSectionId.value,
        searchQuery: searchQuery.value.isEmpty ? null : searchQuery.value,
      );
      searchResults.assignAll(results);
    } finally {
      isLoading.value = false;
    }
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
    filterLocations();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    filterLocations();
  }

  Future<void> selectSection(String sectionId) async {
    selectedSectionId.value = sectionId;
    searchResults.clear(); // Clear previous section's locations immediately
    isLoading.value = true;
    await filterLocations();
  }

  void clearSectionFilter() {
    selectedSectionId.value = '';
    searchResults.clear();
    filterLocations();
  }

  void setStartPoint(String point) {
    selectedStartPoint.value = point;
  }

  Future<void> selectLocation(CampusLocation location) async {
    selectedLocation.value = location;
    routeSteps.clear();
    try {
      final steps = await _repository.getRouteWaypoints(location.id);
      routeSteps.assignAll(steps);
    } catch (e) {
      debugPrint('Error loading location waypoints: $e');
    }
  }

  Future<void> startNavigation() async {
    if (selectedLocation.value == null) return;

    isRouting.value = true;
    currentStepIndex.value = 0;
    try {
      final destLoc = selectedLocation.value!;
      final destLatLng = LatLng(destLoc.latitude, destLoc.longitude);
      final startLatLng = LatLng(destLoc.latitude - 0.0015, destLoc.longitude - 0.0015);

      // 1. Query Mapbox Directions API for live snapped walking route
      final mapboxSteps = await MapboxService.getWalkingDirections(
        start: startLatLng,
        destination: destLatLng,
        locationId: destLoc.id,
      );

      if (mapboxSteps.isNotEmpty) {
        final leadInStep = RouteWaypoint(
          id: 'start-point',
          destinationLocationId: destLoc.id,
          sequenceIndex: -1,
          latitude: startLatLng.latitude,
          longitude: startLatLng.longitude,
          instruction: 'Start from ${selectedStartPoint.value} on Mapbox Walking Route.',
        );
        routeSteps.assignAll([leadInStep, ...mapboxSteps]);
        return;
      }

      // 2. Fallback to database route waypoints
      final steps = await _repository.getRouteWaypoints(destLoc.id);
      final leadInStep = RouteWaypoint(
        id: 'start-point',
        destinationLocationId: destLoc.id,
        sequenceIndex: -1,
        latitude: startLatLng.latitude,
        longitude: startLatLng.longitude,
        instruction: 'Start from ${selectedStartPoint.value} and head towards the first waypoint.',
      );
      
      routeSteps.assignAll([leadInStep, ...steps]);
    } finally {
      isRouting.value = false;
    }
  }

  void nextStep() {
    if (currentStepIndex.value < routeSteps.length - 1) {
      currentStepIndex.value++;
    }
  }

  void previousStep() {
    if (currentStepIndex.value > 0) {
      currentStepIndex.value--;
    }
  }

  void endNavigation() {
    routeSteps.clear();
    selectedLocation.value = null;
    currentStepIndex.value = 0;
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
