// 📁 file_storage_stub.dart

import 'file_storage_service.dart';

class FileStorageStub implements FileStorageService {
  // Catatan: getAppDirectory/getEventImagesDirectoryPath tidak dideklarasikan
  // di interface FileStorageService, jadi ini dihapus atau diubah namanya.
  // Jika ini diperlukan, pastikan itu ada di abstract class.

  @override
  Future<String> saveImage(String sourcePath) async {
    // Sebagai stub, kita hanya mengembalikan path sumber seolah-olah sudah "tersimpan".
    print('Stub mode: Simulating save for: $sourcePath');
    return sourcePath;
  }

  @override
  Future<void> deleteImage(String imagePath) async {
    // Sebagai stub, hanya mencetak log.
    print('Stub mode: Simulating delete for: $imagePath');
  }

  @override
  Future<void> deleteAllUnusedImages(List<String?> usedImagePaths) async {
    // Sebagai stub, kita hanya mencetak log dan tidak melakukan cleanup file.
    print('Stub mode: Skipping cleanup');
  }
}

FileStorageService getFileStorage() => FileStorageStub();
