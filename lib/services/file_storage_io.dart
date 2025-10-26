import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'file_storage_service.dart';

class FileStorageIO implements FileStorageService {
  Future<String> getEventImagesDirectoryPath() async {
    final directory = await getApplicationDocumentsDirectory();
    final eventImagesDir = Directory(path.join(directory.path, 'event_images'));
    if (!await eventImagesDir.exists()) {
      await eventImagesDir.create(recursive: true);
    }
    return eventImagesDir.path;
  }

  @override
  Future<String> saveImage(String sourcePath) async {
    try {
      print('DEBUG FileStorageIO: Starting saveImage for: $sourcePath');

      final dirPath = await getEventImagesDirectoryPath();
      print('DEBUG FileStorageIO: Target directory: $dirPath');

      // Generate unique filename untuk menghindari konflik
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = path.extension(sourcePath);
      final fileName = 'event_image_$timestamp$extension';
      final newPath = path.join(dirPath, fileName);

      print('DEBUG FileStorageIO: New path will be: $newPath');

      final file = File(sourcePath);

      // Cek apakah file sumber ada
      if (!await file.exists()) {
        print('ERROR FileStorageIO: Source file does not exist!');
        throw FileSystemException(
          'Source image file not found. Path: $sourcePath',
          sourcePath,
        );
      }

      print('DEBUG FileStorageIO: Source file exists, copying...');

      // Copy file ke lokasi permanen
      final newFile = await file.copy(newPath);

      print(
          'DEBUG FileStorageIO: Image saved successfully to: ${newFile.path}');

      return newFile.path;
    } catch (e, stackTrace) {
      print('FATAL ERROR in FileStorageIO.saveImage: $e');
      print('STACK TRACE: $stackTrace');
      rethrow; // Penting: lempar error ke atas
    }
  }

  @override
  Future<void> deleteImage(String imagePath) async {
    try {
      print('DEBUG FileStorageIO: Deleting image: $imagePath');
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        print('DEBUG FileStorageIO: Image deleted successfully');
      } else {
        print('WARNING FileStorageIO: Image not found for deletion');
      }
    } catch (e) {
      print('ERROR FileStorageIO.deleteImage: $e');
      // Tidak rethrow karena penghapusan tidak kritis
    }
  }

  @override
  Future<void> deleteAllUnusedImages(List<String?> usedImagePaths) async {
    try {
      print('DEBUG FileStorageIO: Starting cleanup of unused images');
      final validUsedPaths = usedImagePaths.whereType<String>().toSet();
      final dirPath = await getEventImagesDirectoryPath();
      final directory = Directory(dirPath);

      if (!await directory.exists()) {
        print('DEBUG FileStorageIO: Event images directory does not exist');
        return;
      }

      final files = directory.listSync();
      int deletedCount = 0;

      for (var entity in files) {
        if (entity is File) {
          if (!validUsedPaths.contains(entity.path)) {
            await entity.delete();
            deletedCount++;
          }
        }
      }

      print(
          'DEBUG FileStorageIO: Cleanup completed. Deleted $deletedCount unused images');
    } catch (e) {
      print('ERROR FileStorageIO.deleteAllUnusedImages: $e');
      // Tidak rethrow karena cleanup tidak kritis
    }
  }
}

FileStorageService getFileStorage() => FileStorageIO();
