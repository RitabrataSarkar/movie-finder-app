// lib/models/actor_details.dart
class ActorDetails {
  final String name;
  final String profilePath;
  final String biography;
  final String birthday;
  final String placeOfBirth;

  ActorDetails({
    required this.name,
    required this.profilePath,
    required this.biography,
    required this.birthday,
    required this.placeOfBirth,
  });

  factory ActorDetails.fromJson(Map<String, dynamic> json) {
    return ActorDetails(
      name: json['name'] ?? 'No Name',
      profilePath: json['profile_path'] ?? '',
      biography: json['biography'] ?? 'No biography available.',
      birthday: json['birthday'] ?? 'N/A',
      placeOfBirth: json['place_of_birth'] ?? 'N/A',
    );
  }
}
