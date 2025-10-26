// 📁 file_storage_service.dart

import 'package:flutter/foundation.dart' show kIsWeb;

// Impor bersyarat: File mana yang akan di-*resolve* berdasarkan platform.
// File-file ini HARUS mengekspos fungsi getFileStorage().
import 'file_storage_stub.dart'
    if (dart.library.io) 'file_storage_io.dart'
    if (dart.library.html) 'file_storage_web.dart';

abstract class FileStorageService {
  Future<String> saveImage(String imagePath);
  Future<void> deleteImage(String imagePath);

  // Deklarasi metode yang hilang:
  Future<void> deleteAllUnusedImages(List<String?> usedPaths);

  // Factory constructor menggunakan fungsi yang disediakan oleh conditional import
  factory FileStorageService() => getFileStorage();
}

// Catatan: Fungsi getFileStorage() TIDAK didefinisikan di sini.
// Ia diimpor dari salah satu file di atas (stub, io, atau web).
