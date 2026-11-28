import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../config/mapbox_config.dart';
import '../models/route_waypoint.dart';

class MapboxService {
  /// Fetches Mapbox walking route directions snapped to roads/pathways
  static Future<List<RouteWaypoint>> getWalkingDirections({
    required LatLng start,
    required LatLng destination,
    required String locationId,
  }) async {
    final url = Uri.parse(
      'https://api.mapbox.com/directions/v5/mapbox/walking/'
      '${start.longitude},${start.latitude};${destination.longitude},${destination.latitude}'
      '?geometries=geojson&steps=true&access_token=${MapboxConfig.accessToken}',
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['code'] == 'Ok' && data['routes'] != null && (data['routes'] as List).isNotEmpty) {
          final route = data['routes'][0];
          final stepsJson = route['legs'][0]['steps'] as List;

          final List<RouteWaypoint> waypoints = [];
          for (int i = 0; i < stepsJson.length; i++) {
            final step = stepsJson[i];
            final stepLoc = step['maneuver']['location'] as List; // [lng, lat]
            final instruction = step['maneuver']['instruction'] as String;

            waypoints.add(RouteWaypoint(
              id: 'mapbox_step_$i',
              destinationLocationId: locationId,
              sequenceIndex: i,
              latitude: (stepLoc[1] as num).toDouble(),
              longitude: (stepLoc[0] as num).toDouble(),
              instruction: instruction,
            ));
          }
          return waypoints;
        }
      }
    } catch (e) {
      debugPrint('Mapbox Directions API notice (using fallback waypoints): $e');
    }
    return [];
  }
}
