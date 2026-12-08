/// Persyaratan sistem minimum untuk game PC dari endpoint detail FreeToGame.
class SystemRequirements {
  final String os;
  final String processor;
  final String memory;
  final String graphics;
  final String storage;

  const SystemRequirements({
    required this.os,
    required this.processor,
    required this.memory,
    required this.graphics,
    required this.storage,
  });

  bool get hasAnyValue =>
      _valid(os) ||
      _valid(processor) ||
      _valid(memory) ||
      _valid(graphics) ||
      _valid(storage);

  static bool _valid(String value) =>
      value.isNotEmpty && value != '-' && value != '?';

  factory SystemRequirements.fromJson(Map<String, dynamic> json) {
    return SystemRequirements(
      os: json['os']?.toString().trim() ?? '-',
      processor: json['processor']?.toString().trim() ?? '-',
      memory: json['memory']?.toString().trim() ?? '-',
      graphics: json['graphics']?.toString().trim() ?? '-',
      storage: json['storage']?.toString().trim() ?? '-',
    );
  }

  Map<String, dynamic> toJson() => {
        'os': os,
        'processor': processor,
        'memory': memory,
        'graphics': graphics,
        'storage': storage,
      };
}

/// Model data game dari API FreeToGame.
/// Endpoint daftar (/games) memuat informasi dasar;
/// endpoint detail (/game?id=) menambah description, status,
/// minimum_system_requirements, dan screenshots.
class Game {
  final int id;
  final String title;
  final String thumbnail;
  final String shortDescription;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final String description;
  final String status;
  final String gameUrl;
  final String freetogameProfileUrl;
  final SystemRequirements? minimumSystemRequirements;
  final List<String> screenshots;

  const Game({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.shortDescription,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    required this.description,
    this.status = '',
    this.gameUrl = '',
    this.freetogameProfileUrl = '',
    this.minimumSystemRequirements,
    required this.screenshots,
  });

  factory Game.fromJson(Map<String, dynamic> json) {
    final shots = json['screenshots'];
    final reqJson = json['minimum_system_requirements'];

    return Game(
      id: (json['id'] as num).toInt(),
      title: json['title']?.toString() ?? 'Tanpa judul',
      thumbnail: json['thumbnail']?.toString() ?? '',
      shortDescription: json['short_description']?.toString() ?? '',
      genre: json['genre']?.toString() ?? '-',
      platform: json['platform']?.toString() ?? '-',
      publisher: json['publisher']?.toString() ?? '-',
      developer: json['developer']?.toString() ?? '-',
      releaseDate: json['release_date']?.toString() ?? '-',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      gameUrl: json['game_url']?.toString() ?? '',
      freetogameProfileUrl: json['freetogame_profile_url']?.toString() ?? '',
      minimumSystemRequirements: reqJson is Map<String, dynamic>
          ? SystemRequirements.fromJson(reqJson)
          : null,
      screenshots: shots is List
          ? shots
              .map((e) {
                if (e is String) return e;
                if (e is Map) return e['image']?.toString() ?? '';
                return '';
              })
              .where((url) => url.isNotEmpty)
              .toList()
          : <String>[],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'thumbnail': thumbnail,
        'short_description': shortDescription,
        'genre': genre,
        'platform': platform,
        'publisher': publisher,
        'developer': developer,
        'release_date': releaseDate,
        'description': description,
        'status': status,
        'game_url': gameUrl,
        'freetogame_profile_url': freetogameProfileUrl,
        if (minimumSystemRequirements != null)
          'minimum_system_requirements': minimumSystemRequirements!.toJson(),
        'screenshots': screenshots,
      };
}
