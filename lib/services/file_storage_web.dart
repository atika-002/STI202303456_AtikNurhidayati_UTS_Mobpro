import 'dart:typed_data';
import 'file_storage_service.dart';

class FileStorageWeb implements FileStorageService {
  @override
  Future<String> saveImage(String imagePath) async {
    // Pada web, tidak ada sistem file lokal untuk disimpan/dihapus secara tradisional.
    // Kita bisa return path as-is atau simulasi penyimpanan.
    return imagePath;
  }

  @override
  Future<void> deleteImage(String imagePath) async {
    // Tidak perlu dihapus di Web (stub)
  }

  @override
  Future<void> deleteAllUnusedImages(List<String?> usedImagePaths) async {
    // Implementasi sebagai stub: tidak ada penghapusan file lokal yang dilakukan di lingkungan Web.
    // Metode ini hanya perlu ada agar kontrak (interface) FileStorageService terpenuhi.
  }
}

FileStorageService getFileStorage() => FileStorageWeb();
