import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:convert' show base64Decode; // Untuk Web Base64

import '../providers/event_provider.dart';

class MediaScreen extends StatelessWidget {
  const MediaScreen({super.key});

  // FUNGSI BANTU UNTUK MEMUAT GAMBAR BERDASARKAN PLATFORM
  Widget _buildMediaImage(BuildContext context, String? imagePath) {
    final primaryColor = Theme.of(context).primaryColor;

    if (imagePath == null) {
      return Container(
        color: primaryColor.withOpacity(0.1),
        child: Icon(
          Icons.image_not_supported,
          size: 50,
          color: primaryColor,
        ),
      );
    }

    // 1. MOBILE/DESKTOP: Gunakan Image.file untuk path lokal
    if (!kIsWeb) {
      return Image.file(
        File(imagePath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.broken_image, size: 50, color: Colors.red);
        },
      );
    }

    // 2. WEB: Gunakan Image.network (untuk URL) atau Image.memory (untuk Base64)
    if (imagePath.startsWith('data:image')) {
      try {
        final base64String = imagePath.split(',')[1];
        final bytes = base64Decode(base64String);
        return Image.memory(bytes, fit: BoxFit.cover);
      } catch (e) {
        return const Icon(Icons.broken_image, size: 50, color: Colors.red);
      }
    }

    return Image.network(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.broken_image, size: 50, color: Colors.red);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final secondaryColor = Theme.of(context).colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Galeri Media'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<EventProvider>(
        builder: (context, provider, child) {
          final eventsWithMedia = provider.events.where((event) {
            return event.imagePath != null ||
                (event.videoUrl != null && event.videoUrl!.isNotEmpty);
          }).toList();

          if (eventsWithMedia.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.photo_library,
                    size: 80,
                    color: secondaryColor.withOpacity(0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada media',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.8,
            ),
            itemCount: eventsWithMedia.length,
            itemBuilder: (context, index) {
              final event = eventsWithMedia[index];
              return Card(
                color: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: secondaryColor.withOpacity(0.3)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _buildMediaImage(context, event.imagePath),
                          if (event.videoUrl != null &&
                              event.videoUrl!.isNotEmpty)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.play_circle_filled,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            event.category,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
