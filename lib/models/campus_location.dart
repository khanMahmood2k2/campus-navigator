class CampusLocation {
  final String id;
  final String sectionId;
  final String name;
  final String roomCode;
  final String buildingFloor;
  final String description;
  final double latitude;
  final double longitude;

  const CampusLocation({
    required this.id,
    required this.sectionId,
    required this.name,
    required this.roomCode,
    required this.buildingFloor,
    required this.description,
    required this.latitude,
    required this.longitude,
  });

  CampusLocation copyWith({
    String? id,
    String? sectionId,
    String? name,
    String? roomCode,
    String? buildingFloor,
    String? description,
    double? latitude,
    double? longitude,
  }) {
    return CampusLocation(
      id: id ?? this.id,
      sectionId: sectionId ?? this.sectionId,
      name: name ?? this.name,
      roomCode: roomCode ?? this.roomCode,
      buildingFloor: buildingFloor ?? this.buildingFloor,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'sectionId': sectionId,
    'name': name,
    'roomCode': roomCode,
    'buildingFloor': buildingFloor,
    'description': description,
    'latitude': latitude,
    'longitude': longitude,
  };

  factory CampusLocation.fromJson(Map<String, dynamic> json) {
    return CampusLocation(
      id: json['id'] as String,
      sectionId: json['sectionId'] as String,
      name: json['name'] as String,
      roomCode: json['roomCode'] as String,
      buildingFloor: json['buildingFloor'] as String,
      description: json['description'] as String,
      latitude: json['latitude'] as double,
      longitude: json['longitude'] as double,
    );
  }
}
