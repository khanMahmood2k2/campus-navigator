import '../models/campus_location.dart';
import '../models/campus_section.dart';
import '../models/route_waypoint.dart';
import 'campus_repository.dart';

class MockCampusRepository implements CampusRepository {
  final List<CampusSection> _sections = [
    const CampusSection(id: 's1', name: 'Lecture Rooms'),
    const CampusSection(id: 's2', name: 'Examination Halls'),
    const CampusSection(id: 's3', name: 'Teachers\' Offices'),
    const CampusSection(id: 's4', name: 'Labs'),
    const CampusSection(id: 's5', name: 'Facilities'),
  ];

  final List<CampusLocation> _locations = [
    // Lecture Rooms (s1)
    const CampusLocation(
      id: 'l_a101',
      sectionId: 's1',
      name: 'Lecture Hall A101',
      roomCode: 'A101',
      buildingFloor: 'Academic Block A, Ground Floor',
      description: 'Main lecture hall for 1st year CS students.',
      latitude: 33.7715,
      longitude: 72.8252,
    ),
    const CampusLocation(
      id: 'l_b201',
      sectionId: 's1',
      name: 'Lecture Hall B201',
      roomCode: 'B201',
      buildingFloor: 'Academic Block B, 1st Floor',
      description: 'General purpose lecture hall with audio-visual system.',
      latitude: 33.7718,
      longitude: 72.8255,
    ),

    // Examination Halls (s2)
    const CampusLocation(
      id: 'l_exam_main',
      sectionId: 's2',
      name: 'Main Examination Hall',
      roomCode: 'Exam-01',
      buildingFloor: 'Central Block, 2nd Floor',
      description: 'Primary examination center for semester finals.',
      latitude: 33.7720,
      longitude: 72.8258,
    ),

    // Teachers' Offices (s3) - Official CUI Wah CS Faculty
    const CampusLocation(
      id: 'f1',
      sectionId: 's3',
      name: 'Dr. Muhammad Khalil Afzal',
      roomCode: 'CS-HOD',
      buildingFloor: 'CS Department Block, 1st Floor',
      description: 'Head of Department and Tenured Associate Professor',
      latitude: 33.7716,
      longitude: 72.8253,
    ),
    const CampusLocation(
      id: 'f2',
      sectionId: 's3',
      name: 'Prof. Dr. Ehsan Ullah Munir',
      roomCode: 'CS-Off-02',
      buildingFloor: 'CS Department Block, 1st Floor',
      description: 'Professor',
      latitude: 33.7717,
      longitude: 72.8254,
    ),
    const CampusLocation(
      id: 'f3',
      sectionId: 's3',
      name: 'Prof. Dr. Muhammad Wasif Nisar',
      roomCode: 'CS-Off-03',
      buildingFloor: 'CS Department Block, 1st Floor',
      description: 'Professor',
      latitude: 33.7717,
      longitude: 72.8255,
    ),
    const CampusLocation(
      id: 'f4',
      sectionId: 's3',
      name: 'Dr. Sheraz Anjum',
      roomCode: 'CS-Off-04',
      buildingFloor: 'CS Department Block, 2nd Floor',
      description: 'Professor',
      latitude: 33.7719,
      longitude: 72.8256,
    ),
    const CampusLocation(
      id: 'f5',
      sectionId: 's3',
      name: 'Prof. Dr. Muhammad Sharif',
      roomCode: 'Office Pending',
      buildingFloor: 'Academic Block',
      description: 'Professor. Office location pending verification.',
      latitude: 33.7721,
      longitude: 72.8257,
    ),
    const CampusLocation(
      id: 'f6',
      sectionId: 's3',
      name: 'Dr. Mussarat Yasmin',
      roomCode: 'Office Pending',
      buildingFloor: 'Academic Block',
      description: 'Professor. Office location pending verification.',
      latitude: 33.7722,
      longitude: 72.8258,
    ),
    const CampusLocation(
      id: 'f7',
      sectionId: 's3',
      name: 'Prof. Dr. Nadir Shah',
      roomCode: 'CS-Off-07',
      buildingFloor: 'CS Department Block, 2nd Floor',
      description: 'Tenured Professor',
      latitude: 33.7720,
      longitude: 72.8255,
    ),
    const CampusLocation(
      id: 'f8',
      sectionId: 's3',
      name: 'Dr. Tassawar Iqbal',
      roomCode: 'CS-Off-08',
      buildingFloor: 'CS Department Block, 2nd Floor',
      description: 'Tenured Professor',
      latitude: 33.7721,
      longitude: 72.8256,
    ),
    const CampusLocation(
      id: 'f9',
      sectionId: 's3',
      name: 'Dr. Khalid Iqbal',
      roomCode: 'Office Pending',
      buildingFloor: 'Academic Block',
      description: 'Tenured Professor. Office location pending verification.',
      latitude: 33.7723,
      longitude: 72.8259,
    ),
    const CampusLocation(
      id: 'f10',
      sectionId: 's3',
      name: 'Dr. Jamal Hussain Shah',
      roomCode: 'CS-Off-10',
      buildingFloor: 'CS Department Block, 1st Floor',
      description: 'Tenured Associate Professor',
      latitude: 33.7718,
      longitude: 72.8254,
    ),

    // Labs (s4)
    const CampusLocation(
      id: 'l_se_lab',
      sectionId: 's4',
      name: 'Software Engineering Lab',
      roomCode: 'CS-Lab-1',
      buildingFloor: 'Block A, Ground Floor',
      description: 'Primary software engineering and development laboratory.',
      latitude: 33.7715,
      longitude: 72.8252,
    ),
    const CampusLocation(
      id: 'l_ai_lab',
      sectionId: 's4',
      name: 'AI & Data Science Lab',
      roomCode: 'CS-Lab-3',
      buildingFloor: 'Block B, 1st Floor',
      description: 'High-performance computing lab for machine learning and research.',
      latitude: 33.7719,
      longitude: 72.8256,
    ),

    // Facilities (s5)
    const CampusLocation(
      id: 'l_library',
      sectionId: 's5',
      name: 'Central Library',
      roomCode: 'Lib-Main',
      buildingFloor: 'Library Block, Ground Floor',
      description: 'Main campus library and digital resource center.',
      latitude: 33.7725,
      longitude: 72.8260,
    ),
    const CampusLocation(
      id: 'l_cafe',
      sectionId: 's5',
      name: 'Student Cafeteria',
      roomCode: 'Cafe-01',
      buildingFloor: 'Student Center, Ground Floor',
      description: 'Main campus dining area and refreshments.',
      latitude: 33.7726,
      longitude: 72.8261,
    ),
  ];

  final List<RouteWaypoint> _waypoints = [
    // Official Walking Route from Main Gate to Central Library (faculty_and_navigation.md)
    const RouteWaypoint(
      id: 'w_lib_1',
      destinationLocationId: 'l_library',
      sequenceIndex: 0,
      latitude: 33.7710,
      longitude: 72.8250,
      instruction: 'Start just inside the pedestrian gate at Main Gate and follow the campus walkway.',
    ),
    const RouteWaypoint(
      id: 'w_lib_2',
      destinationLocationId: 'l_library',
      sequenceIndex: 1,
      latitude: 33.7718,
      longitude: 72.8255,
      instruction: 'At the walkway junction, turn left toward the library entrance. [Demo route]',
    ),
    const RouteWaypoint(
      id: 'w_lib_3',
      destinationLocationId: 'l_library',
      sequenceIndex: 2,
      latitude: 33.7725,
      longitude: 72.8260,
      instruction: 'Follow the walkway straight to the library doors.',
    ),

    // Route to SE Lab
    const RouteWaypoint(
      id: 'w_se_1',
      destinationLocationId: 'l_se_lab',
      sequenceIndex: 0,
      latitude: 33.7710,
      longitude: 72.8250,
      instruction: 'Start at Main Gate pedestrian entrance.',
    ),
    const RouteWaypoint(
      id: 'w_se_2',
      destinationLocationId: 'l_se_lab',
      sequenceIndex: 1,
      latitude: 33.7713,
      longitude: 72.8251,
      instruction: 'Walk straight towards Block A entrance.',
    ),
    const RouteWaypoint(
      id: 'w_se_3',
      destinationLocationId: 'l_se_lab',
      sequenceIndex: 2,
      latitude: 33.7715,
      longitude: 72.8252,
      instruction: 'Enter Ground Floor; Software Engineering Lab is on your right.',
    ),
  ];

  @override
  Future<List<CampusSection>> getSections() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_sections);
  }

  @override
  Future<void> addSection(CampusSection section) async {
    _sections.add(section);
  }

  @override
  Future<void> updateSection(CampusSection section) async {
    final index = _sections.indexWhere((s) => s.id == section.id);
    if (index != -1) {
      _sections[index] = section;
    }
  }

  @override
  Future<void> deleteSection(String id) async {
    _sections.removeWhere((s) => s.id == id);
    // Cascade delete locations
    final locationsToDelete = _locations.where((l) => l.sectionId == id).toList();
    for (var loc in locationsToDelete) {
      await deleteLocation(loc.id);
    }
  }

  @override
  Future<List<CampusLocation>> getLocations({String? sectionId, String? searchQuery}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _locations.where((l) {
      bool matchesSection = sectionId == null || l.sectionId == sectionId;
      bool matchesSearch = true;

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.trim().toLowerCase();
        final nameMatches = l.name.toLowerCase().contains(q);
        final roomMatches = l.roomCode.toLowerCase().contains(q);
        final descMatches = l.description.toLowerCase().contains(q);
        final buildingMatches = l.buildingFloor.toLowerCase().contains(q);
        matchesSearch = nameMatches || roomMatches || descMatches || buildingMatches;
      }
      return matchesSection && matchesSearch;
    }).toList();
  }

  @override
  Future<void> addLocation(CampusLocation location) async {
    _locations.add(location);
  }

  @override
  Future<void> updateLocation(CampusLocation location) async {
    final index = _locations.indexWhere((l) => l.id == location.id);
    if (index != -1) {
      _locations[index] = location;
    }
  }

  @override
  Future<void> deleteLocation(String id) async {
    _locations.removeWhere((l) => l.id == id);
    // Cascade delete waypoints
    _waypoints.removeWhere((w) => w.destinationLocationId == id);
  }

  @override
  Future<List<RouteWaypoint>> getRouteWaypoints(String locationId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final result = _waypoints.where((w) => w.destinationLocationId == locationId).toList();
    result.sort((a, b) => a.sequenceIndex.compareTo(b.sequenceIndex));
    return result;
  }

  @override
  Future<void> addWaypoint(RouteWaypoint waypoint) async {
    _waypoints.add(waypoint);
  }

  @override
  Future<void> updateWaypoint(RouteWaypoint waypoint) async {
    final index = _waypoints.indexWhere((w) => w.id == waypoint.id);
    if (index != -1) {
      _waypoints[index] = waypoint;
    }
  }

  @override
  Future<void> deleteWaypoint(String id) async {
    _waypoints.removeWhere((w) => w.id == id);
  }
}
