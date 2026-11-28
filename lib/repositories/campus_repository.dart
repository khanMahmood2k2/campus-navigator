import '../models/campus_location.dart';
import '../models/campus_section.dart';
import '../models/route_waypoint.dart';

abstract class CampusRepository {
  // Sections
  Future<List<CampusSection>> getSections();
  Future<void> addSection(CampusSection section);
  Future<void> updateSection(CampusSection section);
  Future<void> deleteSection(String id);

  // Locations
  Future<List<CampusLocation>> getLocations({String? sectionId, String? searchQuery});
  Future<void> addLocation(CampusLocation location);
  Future<void> updateLocation(CampusLocation location);
  Future<void> deleteLocation(String id);

  // Route Waypoints
  Future<List<RouteWaypoint>> getRouteWaypoints(String locationId);
  Future<void> addWaypoint(RouteWaypoint waypoint);
  Future<void> updateWaypoint(RouteWaypoint waypoint);
  Future<void> deleteWaypoint(String id);
}
