import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:mime/mime.dart';
import '../constants/app_constants.dart';

class FileUtils {
  // Get app documents directory
  static Future<Directory> getAppDocumentsDirectory() async {
    return await getApplicationDocumentsDirectory();
  }

  // Get app cache directory
  static Future<Directory> getAppCacheDirectory() async {
    return await getTemporaryDirectory();
  }

  // Get audio files directory
  static Future<Directory> getAudioDirectory() async {
    final appDir = await getAppDocumentsDirectory();
    final audioDir = Directory('${appDir.path}/audio');
    
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    
    return audioDir;
  }

  // Generate unique file name
  static String generateUniqueFileName(String extension) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'file_${timestamp}.$extension';
  }

  // Generate unique audio file name
  static String generateAudioFileName() {
    return generateUniqueFileName('m4a');
  }

  // Get file size in bytes
  static Future<int> getFileSize(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      return await file.length();
    }
    return 0;
  }

  // Get file size in MB
  static Future<double> getFileSizeMB(String filePath) async {
    final sizeInBytes = await getFileSize(filePath);
    return sizeInBytes / (1024 * 1024);
  }

  // Check if file exists
  static Future<bool> fileExists(String filePath) async {
    final file = File(filePath);
    return await file.exists();
  }

  // Delete file
  static Future<bool> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Copy file
  static Future<String?> copyFile(String sourcePath, String destinationPath) async {
    try {
      final sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) {
        return null;
      }

      final destinationFile = File(destinationPath);
      await sourceFile.copy(destinationPath);
      
      return destinationPath;
    } catch (e) {
      return null;
    }
  }

  // Move file
  static Future<String?> moveFile(String sourcePath, String destinationPath) async {
    try {
      final sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) {
        return null;
      }

      await sourceFile.rename(destinationPath);
      return destinationPath;
    } catch (e) {
      return null;
    }
  }

  // Get MIME type
  static String? getMimeType(String filePath) {
    return lookupMimeType(filePath);
  }

  // Check if file is audio
  static bool isAudioFile(String filePath) {
    final mimeType = getMimeType(filePath);
    return mimeType?.startsWith('audio/') ?? false;
  }

  // Check if audio format is supported
  static bool isSupportedAudioFormat(String filePath) {
    final extension = getFileExtension(filePath).toLowerCase();
    return AppConstants.supportedAudioFormats.contains(extension);
  }

  // Get file extension
  static String getFileExtension(String filePath) {
    return filePath.split('.').last;
  }

  // Get file name without extension
  static String getFileNameWithoutExtension(String filePath) {
    final fileName = getFileName(filePath);
    final lastDotIndex = fileName.lastIndexOf('.');
    if (lastDotIndex != -1) {
      return fileName.substring(0, lastDotIndex);
    }
    return fileName;
  }

  // Get file name from path
  static String getFileName(String filePath) {
    return filePath.split('/').last;
  }

  // Format file size for display
  static String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  // Read file as bytes
  static Future<Uint8List?> readFileAsBytes(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.readAsBytes();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Write bytes to file
  static Future<bool> writeBytesToFile(String filePath, Uint8List bytes) async {
    try {
      final file = File(filePath);
      await file.writeAsBytes(bytes);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Clean up old files (older than specified days)
  static Future<void> cleanupOldFiles(Directory directory, int daysOld) async {
    try {
      if (!await directory.exists()) return;

      final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));
      
      await for (final entity in directory.list()) {
        if (entity is File) {
          final stat = await entity.stat();
          if (stat.modified.isBefore(cutoffDate)) {
            await entity.delete();
          }
        }
      }
    } catch (e) {
      // Ignore cleanup errors
    }
  }

  // Get available storage space
  static Future<int> getAvailableStorageSpace() async {
    try {
      final directory = await getAppDocumentsDirectory();
      final stat = await directory.stat();
      // This is a simplified approach - actual implementation would need platform-specific code
      return 1024 * 1024 * 1024; // Return 1GB as placeholder
    } catch (e) {
      return 0;
    }
  }

  // Check if there's enough storage space
  static Future<bool> hasEnoughStorageSpace(int requiredBytes) async {
    final availableSpace = await getAvailableStorageSpace();
    return availableSpace > requiredBytes;
  }

  // Create directory if it doesn't exist
  static Future<Directory> ensureDirectoryExists(String path) async {
    final directory = Directory(path);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  // Get file creation date
  static Future<DateTime?> getFileCreationDate(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        final stat = await file.stat();
        return stat.modified;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}