// lib/models/cast_member.dart
class CastMember {
  final int id; // ADDED ID
  final String name;
  final String profilePath;
  final String character;

  CastMember({
    required this.id, // ADDED ID
    required this.name,
    required this.profilePath,
    required this.character,
  });

  factory CastMember.fromJson(Map<String, dynamic> json) {
    return CastMember(
      id: json['id'], // ADDED ID
      name: json['name'] ?? 'Unknown',
      profilePath: json['profile_path'] ?? '',
      character: json['character'] ?? 'Unknown',
    );
  }
}

