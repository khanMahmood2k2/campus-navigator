import 'package:flutter_test/flutter_test.dart';
import 'package:campus_navigator/models/campus_location.dart';

void main() {
  group('CampusLocation Model Tests', () {
    test('copyWith updates specified fields only', () {
      const original = CampusLocation(
        id: '1',
        sectionId: 'sec1',
        name: 'Library',
        roomCode: 'LIB-01',
        buildingFloor: 'Floor 1',
        description: 'Main Library',
        latitude: 33.0,
        longitude: 72.0,
      );

      final updated = original.copyWith(name: 'New Library', roomCode: 'LIB-02');

      expect(updated.id, '1');
      expect(updated.name, 'New Library');
      expect(updated.roomCode, 'LIB-02');
      expect(updated.latitude, 33.0);
    });

    test('toJson and fromJson work correctly', () {
      const original = CampusLocation(
        id: '1',
        sectionId: 'sec1',
        name: 'Library',
        roomCode: 'LIB-01',
        buildingFloor: 'Floor 1',
        description: 'Main Library',
        latitude: 33.0,
        longitude: 72.0,
      );

      final json = original.toJson();
      final fromJson = CampusLocation.fromJson(json);

      expect(fromJson.id, original.id);
      expect(fromJson.name, original.name);
      expect(fromJson.latitude, original.latitude);
    });
  });
}
