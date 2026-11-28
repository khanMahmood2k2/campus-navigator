class RouteWaypoint {
  final String id;
  final String destinationLocationId;
  final int sequenceIndex;
  final double latitude;
  final double longitude;
  final String instruction;

  const RouteWaypoint({
    required this.id,
    required this.destinationLocationId,
    required this.sequenceIndex,
    required this.latitude,
    required this.longitude,
    required this.instruction,
  });

  RouteWaypoint copyWith({
    String? id,
    String? destinationLocationId,
    int? sequenceIndex,
    double? latitude,
    double? longitude,
    String? instruction,
  }) {
    return RouteWaypoint(
      id: id ?? this.id,
      destinationLocationId: destinationLocationId ?? this.destinationLocationId,
      sequenceIndex: sequenceIndex ?? this.sequenceIndex,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      instruction: instruction ?? this.instruction,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'destinationLocationId': destinationLocationId,
    'sequenceIndex': sequenceIndex,
    'latitude': latitude,
    'longitude': longitude,
    'instruction': instruction,
  };

  factory RouteWaypoint.fromJson(Map<String, dynamic> json) {
    return RouteWaypoint(
      id: json['id'] as String,
      destinationLocationId: json['destinationLocationId'] as String,
      sequenceIndex: json['sequenceIndex'] as int,
      latitude: json['latitude'] as double,
      longitude: json['longitude'] as double,
      instruction: json['instruction'] as String,
    );
  }
}
