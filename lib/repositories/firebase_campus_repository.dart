import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/campus_location.dart';
import '../models/campus_section.dart';
import '../models/route_waypoint.dart';
import 'campus_repository.dart';
import 'mock_campus_repository.dart';

class FirebaseCampusRepository implements CampusRepository {
  final MockCampusRepository _fallbackRepo = MockCampusRepository();
  bool _isSeeded = false;

  FirebaseFirestore? get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      return null;
    }
  }

  Future<void> _ensureSeeded() async {
    if (_isSeeded || _firestore == null) return;
    try {
      final snapshot = await _firestore!.collection('sections').limit(1).get().timeout(const Duration(seconds: 8));
      if (snapshot.docs.isEmpty) {
        debugPrint('Seeding default campus data into Firestore database...');
        final sections = await _fallbackRepo.getSections();
        for (var s in sections) {
          await addSection(s);
        }
        final locations = await _fallbackRepo.getLocations();
        for (var l in locations) {
          await addLocation(l);
          final wps = await _fallbackRepo.getRouteWaypoints(l.id);
          for (var w in wps) {
            await addWaypoint(w);
          }
        }
        debugPrint('Seeding default campus data to Firestore complete!');
      }
      _isSeeded = true;
    } catch (e) {
      debugPrint('Firestore auto-seed notice (using local fallback if offline): $e');
    }
  }

  // --- Sections ---
  @override
  Future<List<CampusSection>> getSections() async {
    if (_firestore == null) return await _fallbackRepo.getSections();
    try {
      await _ensureSeeded();
      final snapshot = await _firestore!.collection('sections').get().timeout(const Duration(seconds: 8));
      if (snapshot.docs.isEmpty) return await _fallbackRepo.getSections();
      return snapshot.docs.map((doc) => CampusSection.fromJson(doc.data())).toList();
    } catch (e) {
      debugPrint('Firestore getSections notice: $e');
      return await _fallbackRepo.getSections();
    }
  }

  @override
  Future<void> addSection(CampusSection section) async {
    await _fallbackRepo.addSection(section);
    try {
      await _firestore?.collection('sections').doc(section.id).set(section.toJson());
    } catch (e) {
      debugPrint('Firestore addSection error: $e');
    }
  }

  @override
  Future<void> updateSection(CampusSection section) async {
    await _fallbackRepo.updateSection(section);
    try {
      await _firestore?.collection('sections').doc(section.id).update(section.toJson());
    } catch (e) {
      debugPrint('Firestore updateSection error: $e');
    }
  }

  @override
  Future<void> deleteSection(String id) async {
    await _fallbackRepo.deleteSection(id);
    if (_firestore == null) return;
    try {
      await _firestore!.collection('sections').doc(id).delete();
      final locationsSnapshot = await _firestore!.collection('locations').where('sectionId', isEqualTo: id).get();
      final batch = _firestore!.batch();
      for (var doc in locationsSnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Firestore deleteSection error: $e');
    }
  }

  // --- Locations ---
  @override
  Future<List<CampusLocation>> getLocations({String? sectionId, String? searchQuery}) async {
    if (_firestore == null) return _fallbackRepo.getLocations(sectionId: sectionId, searchQuery: searchQuery);
    try {
      await _ensureSeeded();
      Query query = _firestore!.collection('locations');

      if (sectionId != null && sectionId.isNotEmpty) {
        query = query.where('sectionId', isEqualTo: sectionId);
      }

      final snapshot = await query.get().timeout(const Duration(seconds: 8));
      if (snapshot.docs.isEmpty) {
        return await _fallbackRepo.getLocations(sectionId: sectionId, searchQuery: searchQuery);
      }

      var results = snapshot.docs.map((doc) => CampusLocation.fromJson(doc.data() as Map<String, dynamic>)).toList();

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.trim().toLowerCase();
        results = results.where((l) {
          final nameMatches = l.name.toLowerCase().contains(q);
          final roomMatches = l.roomCode.toLowerCase().contains(q);
          final descMatches = l.description.toLowerCase().contains(q);
          final buildingMatches = l.buildingFloor.toLowerCase().contains(q);
          return nameMatches || roomMatches || descMatches || buildingMatches;
        }).toList();
      }

      return results;
    } catch (e) {
      debugPrint('Firestore getLocations notice: $e');
      return _fallbackRepo.getLocations(sectionId: sectionId, searchQuery: searchQuery);
    }
  }

  @override
  Future<void> addLocation(CampusLocation location) async {
    await _fallbackRepo.addLocation(location);
    try {
      await _firestore?.collection('locations').doc(location.id).set(location.toJson());
    } catch (e) {
      debugPrint('Firestore addLocation error: $e');
    }
  }

  @override
  Future<void> updateLocation(CampusLocation location) async {
    await _fallbackRepo.updateLocation(location);
    try {
      await _firestore?.collection('locations').doc(location.id).update(location.toJson());
    } catch (e) {
      debugPrint('Firestore updateLocation error: $e');
    }
  }

  @override
  Future<void> deleteLocation(String id) async {
    await _fallbackRepo.deleteLocation(id);
    if (_firestore == null) return;
    try {
      await _firestore!.collection('locations').doc(id).delete();
      final waypointsSnapshot = await _firestore!.collection('waypoints').where('destinationLocationId', isEqualTo: id).get();
      final batch = _firestore!.batch();
      for (var doc in waypointsSnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Firestore deleteLocation error: $e');
    }
  }

  // --- Waypoints ---
  @override
  Future<List<RouteWaypoint>> getRouteWaypoints(String locationId) async {
    if (_firestore == null) return _fallbackRepo.getRouteWaypoints(locationId);
    try {
      await _ensureSeeded();
      final snapshot = await _firestore!.collection('waypoints')
          .where('destinationLocationId', isEqualTo: locationId)
          .get()
          .timeout(const Duration(seconds: 8));

      var list = snapshot.docs.map((doc) => RouteWaypoint.fromJson(doc.data())).toList();

      if (list.isEmpty) {
        final fallbackList = await _fallbackRepo.getRouteWaypoints(locationId);
        if (fallbackList.isNotEmpty) return fallbackList;
      }

      list.sort((a, b) => a.sequenceIndex.compareTo(b.sequenceIndex));
      return list;
    } catch (e) {
      debugPrint('Firestore getRouteWaypoints notice: $e');
      return _fallbackRepo.getRouteWaypoints(locationId);
    }
  }

  @override
  Future<void> addWaypoint(RouteWaypoint waypoint) async {
    await _fallbackRepo.addWaypoint(waypoint);
    try {
      await _firestore?.collection('waypoints').doc(waypoint.id).set(waypoint.toJson());
    } catch (e) {
      debugPrint('Firestore addWaypoint error: $e');
    }
  }

  @override
  Future<void> updateWaypoint(RouteWaypoint waypoint) async {
    await _fallbackRepo.updateWaypoint(waypoint);
    try {
      await _firestore?.collection('waypoints').doc(waypoint.id).update(waypoint.toJson());
    } catch (e) {
      debugPrint('Firestore updateWaypoint error: $e');
    }
  }

  @override
  Future<void> deleteWaypoint(String id) async {
    await _fallbackRepo.deleteWaypoint(id);
    if (_firestore == null) return;
    try {
      await _firestore!.collection('waypoints').doc(id).delete();
    } catch (e) {
      debugPrint('Firestore deleteWaypoint error: $e');
    }
  }
}
