import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';

class OfflineQueue {
  static const _key = 'pending_reports';

  static Future<List<Map<String, dynamic>>> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.cast<Map<String, dynamic>>();
  }

  static Future<void> _save(List<Map<String, dynamic>> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(list));
  }

  static Future<void> enqueue(Map<String, dynamic> item) async {
    final list = await _load();
    list.add(item);
    await _save(list);
  }

  static Future<void> flush() async {
    final list = await _load();
    if (list.isEmpty) return;

    final remaining = <Map<String, dynamic>>[];

    for (final item in list) {
      try {
        final kind = item['kind'] as String? ?? '';
        final payload = Map<String, dynamic>.from(item['payload'] ?? {});

        // If there's a local imagePath, upload it first
        if (item.containsKey('imagePath') &&
            (item['imagePath'] as String).isNotEmpty) {
          final path = item['imagePath'] as String;
          final file = File(path);
          if (await file.exists()) {
            final upload = await ApiService.uploadImage(file);
            if (upload.containsKey('url')) {
              payload['imageUrl'] = upload['url'];
            }
          }
        }

        if (kind == 'sindbad') {
          await ApiService.createSindbadReport(
            title: payload['title'] ?? '',
            description: payload['description'] ?? '',
            tag: payload['tag'] ?? '',
            imageUrl: payload['imageUrl'] ?? '',
          );
        } else if (kind == 'sea') {
          await ApiService.createSeaReport(
            type: payload['type'] ?? '',
            location: payload['location'] ?? '',
            severity: payload['severity'] ?? '',
            imageUrl: payload['imageUrl'] ?? '',
          );
        } else {
          // unknown kind - keep it
          remaining.add(item);
        }
      } catch (_) {
        remaining.add(item);
      }
    }

    await _save(remaining);
  }
}
