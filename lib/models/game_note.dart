/// Model catatan/ulasan pribadi pengguna untuk setiap game (disimpan lokal).
class GameNote {
  final int gameId;
  final String gameTitle;
  final String note;
  final int rating;
  final DateTime updatedAt;

  const GameNote({
    required this.gameId,
    required this.gameTitle,
    required this.note,
    required this.rating,
    required this.updatedAt,
  });

  factory GameNote.fromJson(Map<String, dynamic> json) {
    return GameNote(
      gameId: (json['gameId'] as num).toInt(),
      gameTitle: json['gameTitle']?.toString() ?? 'Game',
      note: json['note']?.toString() ?? '',
      rating: ((json['rating'] as num?)?.toInt() ?? 5).clamp(1, 5),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'gameId': gameId,
        'gameTitle': gameTitle,
        'note': note,
        'rating': rating,
        'updatedAt': updatedAt.toIso8601String(),
      };
}
