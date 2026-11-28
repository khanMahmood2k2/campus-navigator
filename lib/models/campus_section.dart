class CampusSection {
  final String id;
  final String name;

  const CampusSection({
    required this.id,
    required this.name,
  });

  CampusSection copyWith({
    String? id,
    String? name,
  }) {
    return CampusSection(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  // Basic serialization if needed later
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };

  factory CampusSection.fromJson(Map<String, dynamic> json) {
    return CampusSection(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }
}
