import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/game.dart';

/// Exception dengan pesan yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class GameService {
  static const String _host = 'www.freetogame.com';
  static const Duration _timeout = Duration(seconds: 15);

  /// GET https://www.freetogame.com/api/games[?category=...&platform=...&sort-by=...]
  Future<List<Game>> fetchGames({
    String? category,
    String? platform,
    String? sortBy,
  }) async {
    final params = <String, String>{};
    if (category != null && category.isNotEmpty) {
      params['category'] = category;
    }
    if (platform != null && platform.isNotEmpty && platform != 'all') {
      params['platform'] = platform;
    }
    if (sortBy != null && sortBy.isNotEmpty && sortBy != 'relevance') {
      params['sort-by'] = sortBy;
    }

    final uri = Uri.https(
      _host,
      '/api/games',
      params.isEmpty ? null : params,
    );
    final data = await _getJson(uri, allowNotFoundEmpty: true);
    if (data is Map<String, dynamic> && data['status'] == 0) {
      return [];
    }
    if (data is! List) {
      throw ApiException('Format data dari server tidak sesuai.');
    }
    return data
        .map((e) => Game.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET https://www.freetogame.com/api/game?id=...
  Future<Game> fetchDetail(int id) async {
    final uri = Uri.https(_host, '/api/game', {'id': '$id'});
    final data = await _getJson(uri);
    if (data is! Map<String, dynamic>) {
      throw ApiException('Format data dari server tidak sesuai.');
    }
    return Game.fromJson(data);
  }

  Future<dynamic> _getJson(Uri uri, {bool allowNotFoundEmpty = false}) async {
    try {
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode == 404) {
        if (allowNotFoundEmpty) {
          return const <dynamic>[];
        }
        throw ApiException('Data tidak ditemukan (404).');
      }
      if (response.statusCode != 200) {
        throw ApiException(
          'Server mengembalikan status ${response.statusCode}.',
        );
      }
      return jsonDecode(response.body);
    } on SocketException {
      throw ApiException('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw ApiException('Server terlalu lama merespons (timeout).');
    } on http.ClientException {
      throw ApiException('Gagal terhubung ke server.');
    } on FormatException {
      throw ApiException('Data dari server tidak dapat dibaca.');
    }
  }
}
