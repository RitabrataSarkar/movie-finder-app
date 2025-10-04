class MovieTrailer {
  final String key;
  final String name;
  final String site;
  final String type;

  MovieTrailer({
    required this.key,
    required this.name,
    required this.site,
    required this.type,
  });

  factory MovieTrailer.fromJson(Map<String, dynamic> json) {
    return MovieTrailer(
      key: json['key'] ?? '',
      name: json['name'] ?? '',
      site: json['site'] ?? '',
      type: json['type'] ?? '',
    );
  }
}