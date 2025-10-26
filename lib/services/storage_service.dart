import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event_model.dart';

class StorageService {
  static const String _eventsKey = 'events';

  /// 🔹 Simpan semua event ke SharedPreferences (persistent)
  Future<void> saveEvents(List<Event> events) async {
    try {
      print('DEBUG StorageService: Saving ${events.length} events');

      final prefs = await SharedPreferences.getInstance();
      final eventsJson = events.map((e) => e.toJson()).toList();
      final jsonString = jsonEncode(eventsJson);

      print(
          'DEBUG StorageService: JSON length: ${jsonString.length} characters');

      // ⚠️ Warning jika data terlalu besar (SharedPreferences limit ~2MB di Android)
      if (jsonString.length > 1000000) {
        print(
            'WARNING: Data size is very large (${jsonString.length} chars). Consider using alternative storage.');
      }

      final success = await prefs.setString(_eventsKey, jsonString);

      if (success) {
        print('DEBUG StorageService: Events saved successfully');
      } else {
        print('ERROR StorageService: Failed to save events');
        throw Exception('Failed to save events to SharedPreferences');
      }
    } catch (e, stackTrace) {
      print('ERROR StorageService.saveEvents: $e');
      print('STACK TRACE: $stackTrace');
      rethrow;
    }
  }

  /// 🔹 Muat kembali event dari SharedPreferences
  Future<List<Event>> loadEvents() async {
    try {
      print('DEBUG StorageService: Loading events');

      final prefs = await SharedPreferences.getInstance();
      final eventsString = prefs.getString(_eventsKey);

      if (eventsString == null) {
        print('DEBUG StorageService: No events found');
        return [];
      }

      print(
          'DEBUG StorageService: Found events data (${eventsString.length} chars)');

      final List<dynamic> eventsJson = jsonDecode(eventsString);
      final events = eventsJson.map((json) => Event.fromJson(json)).toList();

      print('DEBUG StorageService: Loaded ${events.length} events');

      return events;
    } catch (e, stackTrace) {
      print('ERROR StorageService.loadEvents: $e');
      print('STACK TRACE: $stackTrace');

      // Jika ada error parsing, kembalikan list kosong agar app tidak crash
      return [];
    }
  }

  /// 🔹 (Opsional) Menyimpan gambar dari ImagePicker agar tidak hilang
  /// Hanya untuk Mobile/Desktop - Web menggunakan base64
  Future<String> saveImagePermanently(File imageFile) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final name = imageFile.path.split('/').last;
      final newImage = await imageFile.copy('${directory.path}/$name');
      return newImage.path;
    } catch (e) {
      print('ERROR StorageService.saveImagePermanently: $e');
      rethrow;
    }
  }

  /// 🔹 Clear all events (untuk debugging)
  Future<void> clearAllEvents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_eventsKey);
      print('DEBUG StorageService: All events cleared');
    } catch (e) {
      print('ERROR StorageService.clearAllEvents: $e');
    }
  }
}
