import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/storage_service.dart';
import '../services/file_storage_service.dart';

class EventProvider extends ChangeNotifier {
  final List<Event> _events = [];
  final StorageService _storageService = StorageService();
  final FileStorageService _fileStorageService = FileStorageService();

  List<Event> get events => _events;

  EventProvider() {
    loadEvents();
  }

  Future<void> loadEvents() async {
    try {
      print('DEBUG EventProvider: Loading events...');
      final loadedEvents = await _storageService.loadEvents();
      _events.clear();
      _events.addAll(loadedEvents);
      print('DEBUG EventProvider: Loaded ${_events.length} events');
      notifyListeners();
    } catch (e, stackTrace) {
      print('ERROR EventProvider.loadEvents: $e');
      print('STACK TRACE: $stackTrace');
      // Jangan throw error, biarkan app tetap jalan dengan list kosong
    }
  }

  Future<void> addEvent(Event event) async {
    try {
      print('DEBUG EventProvider: Adding event: ${event.title}');
      _events.add(event);
      await _storageService.saveEvents(_events);
      print('DEBUG EventProvider: Event saved successfully');
      notifyListeners();
    } catch (e, stackTrace) {
      print('ERROR EventProvider.addEvent: $e');
      print('STACK TRACE: $stackTrace');
      // Rollback jika gagal
      _events.removeWhere((e) => e.id == event.id);
      rethrow; // Lempar error ke atas agar AddEventScreen bisa handle
    }
  }

  Future<void> updateEvent(Event event) async {
    try {
      print('DEBUG EventProvider: Updating event: ${event.title}');
      final index = _events.indexWhere((e) => e.id == event.id);
      if (index != -1) {
        final oldEvent = _events[index];

        // 🧹 Hapus gambar lama jika berbeda dengan gambar baru
        if (oldEvent.imagePath != null &&
            oldEvent.imagePath != event.imagePath) {
          try {
            await _fileStorageService.deleteImage(oldEvent.imagePath!);
            print('DEBUG: Old image deleted: ${oldEvent.imagePath}');
          } catch (e) {
            print('WARNING: Failed to delete old image: $e');
            // Lanjutkan meskipun gagal hapus gambar lama
          }
        }

        _events[index] = event;
        await _storageService.saveEvents(_events);
        print('DEBUG EventProvider: Event updated successfully');
        notifyListeners();
      } else {
        print('WARNING: Event with id ${event.id} not found');
      }
    } catch (e, stackTrace) {
      print('ERROR EventProvider.updateEvent: $e');
      print('STACK TRACE: $stackTrace');
      rethrow; // Lempar error ke atas
    }
  }

  Future<void> deleteEvent(String id) async {
    try {
      print('DEBUG EventProvider: Deleting event id: $id');
      final event = _events.firstWhere((e) => e.id == id);

      if (event.imagePath != null) {
        try {
          await _fileStorageService.deleteImage(event.imagePath!);
          print('DEBUG: Image deleted: ${event.imagePath}');
        } catch (e) {
          print('WARNING: Failed to delete image: $e');
          // Lanjutkan hapus event meskipun gagal hapus gambar
        }
      }

      _events.removeWhere((e) => e.id == id);
      await _storageService.saveEvents(_events);
      print('DEBUG EventProvider: Event deleted successfully');
      notifyListeners();
    } catch (e, stackTrace) {
      print('ERROR EventProvider.deleteEvent: $e');
      print('STACK TRACE: $stackTrace');
      rethrow;
    }
  }

  List<Event> getEventsByCategory(String category) {
    return _events.where((e) => e.category == category).toList();
  }

  Event? getEventById(String id) {
    try {
      return _events.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> cleanupUnusedImages() async {
    try {
      print('DEBUG EventProvider: Cleaning up unused images...');
      final usedPaths = _events.map((e) => e.imagePath).toList();
      await _fileStorageService.deleteAllUnusedImages(usedPaths);
      print('DEBUG EventProvider: Cleanup completed');
    } catch (e, stackTrace) {
      print('ERROR EventProvider.cleanupUnusedImages: $e');
      print('STACK TRACE: $stackTrace');
      // Jangan throw error, cleanup bukan operasi kritis
    }
  }
}
