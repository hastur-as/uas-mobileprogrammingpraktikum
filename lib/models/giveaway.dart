/// Model data giveaway/promo game gratis dari API GamerPower.
class Giveaway {
  final int id;
  final String title;
  final String worth;
  final String thumbnail;
  final String image;
  final String description;
  final String instructions;
  final String openGiveawayUrl;
  final String publishedDate;
  final String type;
  final String platforms;
  final String endDate;
  final int users;
  final String status;

  const Giveaway({
    required this.id,
    required this.title,
    required this.worth,
    required this.thumbnail,
    required this.image,
    required this.description,
    required this.instructions,
    required this.openGiveawayUrl,
    required this.publishedDate,
    required this.type,
    required this.platforms,
    required this.endDate,
    required this.users,
    required this.status,
  });

  factory Giveaway.fromJson(Map<String, dynamic> json) {
    return Giveaway(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? 'Giveaway Game',
      worth: json['worth']?.toString() ?? 'Gratis',
      thumbnail: json['thumbnail']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      instructions: json['instructions']?.toString() ?? '',
      openGiveawayUrl: json['open_giveaway_url']?.toString() ?? '',
      publishedDate: json['published_date']?.toString() ?? '-',
      type: json['type']?.toString() ?? 'Game',
      platforms: json['platforms']?.toString() ?? '-',
      endDate: json['end_date']?.toString() ?? 'N/A',
      users: (json['users'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'Active',
    );
  }
}
