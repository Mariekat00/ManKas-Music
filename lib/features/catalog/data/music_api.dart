import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;

import '../../../core/constants/app_constants.dart';

enum MusicSource { jamendo, ccmixter }

class MusicTrack {
  final int id;
  final String name;
  final String artistName;
  final String albumName;
  final String? previewUrl;
  final String? artworkUrl;
  final int? durationMs;
  final String? trackViewUrl;
  final String? genre;
  final bool isStreamable;
  final MusicSource source;
  String? archiveMp3Url;
  String? jamendoDownloadUrl;

  MusicTrack({
    required this.id,
    required this.name,
    required this.artistName,
    required this.albumName,
    this.previewUrl,
    this.artworkUrl,
    this.durationMs,
    this.trackViewUrl,
    this.genre,
    this.isStreamable = false,
    this.source = MusicSource.jamendo,
    this.archiveMp3Url,
    this.jamendoDownloadUrl,
  });

  bool get hasFullMp3 => jamendoDownloadUrl != null || archiveMp3Url != null;
  bool get isPreview => !hasFullMp3;

  String get fullDownloadUrl => jamendoDownloadUrl ?? archiveMp3Url ?? previewUrl ?? '';

  String get previewDuration {
    if (durationMs == null) return '';
    final sec = (durationMs! / 1000).round();
    if (sec <= 35) return '30s';
    return '${(sec / 60).floor()}m${(sec % 60).toString().padLeft(2, '0')}';
  }

  String get audioFormat {
    if (hasFullMp3) return 'MP3';
    if (previewUrl != null) {
      if (previewUrl!.contains('.m4a')) return 'M4A';
      if (previewUrl!.contains('.mp3')) return 'MP3';
    }
    return '';
  }

  factory MusicTrack.fromJamendo(Map<String, dynamic> json) {
    final audioUrl = json['audio'] as String?;
    final audiodownloadAllowed = json['audiodownload_allowed'] as bool? ?? false;
    final albumImage = json['album_image'] as String?;
    final durationSec = json['duration'] as int? ?? 0;

    return MusicTrack(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Inconnu',
      artistName: json['artist_name'] as String? ?? 'Artiste inconnu',
      albumName: json['album_name'] as String? ?? 'Album inconnu',
      previewUrl: audioUrl,
      artworkUrl: albumImage,
      durationMs: durationSec * 1000,
      trackViewUrl: json['shareurl'] as String?,
      genre: json['musicinfo']?['tags']?['genres']?.isNotEmpty == true
          ? (json['musicinfo']['tags']['genres'] as List).first as String?
          : null,
      isStreamable: true,
      source: MusicSource.jamendo,
      jamendoDownloadUrl: audiodownloadAllowed ? json['audiodownload'] as String? : null,
    );
  }

  factory MusicTrack.fromCcmixter(Map<String, dynamic> json, int index) {
    final uploadUrl = json['upload_url'] as String?;
    final artistName = json['artist'] as String? ?? 'Artiste inconnu';
    final songName = json['song'] as String? ?? 'Inconnu';

    return MusicTrack(
      id: -1 - index,
      name: songName,
      artistName: artistName,
      albumName: 'ccMixter',
      previewUrl: uploadUrl,
      artworkUrl: json['extra'] is Map ? (json['extra'] as Map)['pic_medium'] as String? : null,
      durationMs: null,
      trackViewUrl: json['upload_page_url'] as String?,
      genre: null,
      isStreamable: true,
      source: MusicSource.ccmixter,
      archiveMp3Url: uploadUrl,
    );
  }
}

class MusicApi {
  static const _timeout = Duration(seconds: 10);

  static Future<List<MusicTrack>> _searchJamendo(String query, {int limit = 20}) async {
    try {
      final clientId = AppConstants.jamendoClientId;
      if (clientId.isEmpty) return [];
      final url = Uri.parse(
        'https://api.jamendo.com/v3.0/tracks/?client_id=$clientId'
        '&search=${Uri.encodeComponent(query)}'
        '&limit=$limit'
        '&include=musicinfo'
        '&order=relevance'
        '&audiodownload_allowed=1',
      );
      final response = await http.get(url).timeout(_timeout);
      if (response.statusCode != 200) return [];
      final data = jsonDecode(response.body);
      final results = data['results'] as List? ?? [];
      return results.map((j) => MusicTrack.fromJamendo(j as Map<String, dynamic>)).toList();
    } catch (e) {
      developer.log('Jamendo search error: $e', name: 'MusicApi');
      return [];
    }
  }

  static Future<List<MusicTrack>> _searchCcmixter(String query, {int limit = 15}) async {
    try {
      final url = Uri.parse(
        'https://ccmixter.org/api/query?f=json&datasource=uploads'
        '&t=${Uri.encodeComponent(query)}&limit=$limit',
      );
      final response = await http.get(url).timeout(_timeout);
      if (response.statusCode != 200) return [];
      final data = jsonDecode(response.body) as List? ?? [];
      return data.asMap().entries
          .map((e) => MusicTrack.fromCcmixter(e.value as Map<String, dynamic>, e.key))
          .toList();
    } catch (e) {
      developer.log('ccMixter search error: $e', name: 'MusicApi');
      return [];
    }
  }

  static Future<List<MusicTrack>> search(String query, {int limit = 25}) async {
    final results = await Future.wait([
      _searchJamendo(query, limit: limit),
      _searchCcmixter(query, limit: 15),
    ]);
    final merged = [...results[0], ...results[1]];
    merged.shuffle();
    return merged.take(limit).toList();
  }

  static Future<List<MusicTrack>> searchTop(String query, {int limit = 10}) async {
    final results = await Future.wait([
      _searchJamendo(query, limit: limit),
      _searchCcmixter(query, limit: 8),
    ]);
    final merged = [...results[0], ...results[1]];
    merged.shuffle();
    return merged.take(limit).toList();
  }

  static Future<String?> findOnArchive(String artist, String title) async {
    try {
      final query = '$artist $title';
      final searchUrl = Uri.parse(
        'https://archive.org/advancedsearch.php?q=${Uri.encodeComponent(query)}&fl[]=identifier,title&rows=3&output=json',
      );
      final searchResp = await http.get(searchUrl).timeout(const Duration(seconds: 8));
      if (searchResp.statusCode != 200) return null;

      final searchData = jsonDecode(searchResp.body);
      final docs = searchData['response']?['docs'] as List? ?? [];
      if (docs.isEmpty) return null;

      for (final doc in docs) {
        final identifier = doc['identifier'] as String?;
        if (identifier == null) continue;

        final filesUrl = Uri.parse('https://archive.org/metadata/$identifier/files');
        final filesResp = await http.get(filesUrl).timeout(const Duration(seconds: 8));
        if (filesResp.statusCode != 200) continue;

        final filesData = jsonDecode(filesResp.body);
        final results = filesData['result'] as List? ?? [];

        for (final file in results) {
          final name = file['name'] as String? ?? '';
          final format = file['format'] as String? ?? '';
          if ((format.contains('MP3') || name.endsWith('.mp3')) && !name.endsWith('_spectrogram.png')) {
            return 'https://archive.org/download/$identifier/${Uri.encodeComponent(name)}';
          }
        }
      }
    } catch (e) {
      developer.log('Archive.org search error: $e', name: 'MusicApi');
    }
    return null;
  }
}
