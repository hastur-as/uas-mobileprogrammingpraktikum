import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/giveaway.dart';
import 'game_service.dart';

/// Service untuk mengambil daftar giveaway/promo game gratis dari API GamerPower.
class GiveawayService {
  static const String _host = 'www.gamerpower.com';
  static const Duration _timeout = Duration(seconds: 15);

  /// GET https://www.gamerpower.com/api/giveaways[?platform=...&sort-by=...]
  Future<List<Giveaway>> fetchGiveaways({
    String? platform,
    String sortBy = 'popularity',
  }) async {
    final params = <String, String>{
      'sort-by': sortBy,
    };
    if (platform != null && platform.isNotEmpty && platform != 'all') {
      params['platform'] = platform;
    }

    final uri = Uri.https(_host, '/api/giveaways', params);

    try {
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode == 404 || response.statusCode == 201) {
        return [];
      }
      if (response.statusCode != 200) {
        throw ApiException(
          'Server giveaway mengembalikan status ${response.statusCode}.',
        );
      }
      final data = jsonDecode(response.body);
      if (data is Map<String, dynamic> && data['status'] == 0) {
        return [];
      }
      if (data is! List) {
        throw ApiException('Format data giveaway tidak sesuai.');
      }
      return data
          .map((e) => Giveaway.fromJson(e as Map<String, dynamic>))
          .toList();
    } on SocketException {
      throw ApiException('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw ApiException('Server giveaway terlalu lama merespons (timeout).');
    } on http.ClientException {
      throw ApiException('Gagal terhubung ke server giveaway.');
    } on FormatException {
      throw ApiException('Data giveaway dari server tidak dapat dibaca.');
    }
  }
}
