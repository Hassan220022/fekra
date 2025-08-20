import 'dart:io';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../utils/logger.dart';
import '../utils/app_error.dart';
import '../utils/file_utils.dart';

class AudioFileMetadata {
  final String id;
  final String ideaId;
  final String filePath;
  final int? fileSize;
  final int? duration;
  final String? mimeType;
  final DateTime createdAt;

  const AudioFileMetadata({
    required this.id,
    required this.ideaId,
    required this.filePath,
    this.fileSize,
    this.duration,
    this.mimeType,
    required this.createdAt,
  });

  factory AudioFileMetadata.fromJson(Map<String, dynamic> json) {
    return AudioFileMetadata(
      id: json['id'],
      ideaId: json['idea_id'],
      filePath: json['file_path'],
      fileSize: json['file_size'],
      duration: json['duration'],
      mimeType: json['mime_type'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'idea_id': ideaId,
      'file_path': filePath,
      'file_size': fileSize,
      'duration': duration,
      'mime_type': mimeType,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

abstract class AudioFileRepository {
  Future<String> uploadAudioFile(String localFilePath, String ideaId);
  Future<Uint8List?> downloadAudioFile(String filePath);
  Future<void> deleteAudioFile(String filePath);
  Future<AudioFileMetadata> saveAudioMetadata(AudioFileMetadata metadata);
  Future<AudioFileMetadata?> getAudioMetadata(String ideaId);
  Future<void> deleteAudioMetadata(String ideaId);
  Future<String> getSignedUrl(String filePath, {Duration? expiresIn});
}

class SupabaseAudioFileRepository implements AudioFileRepository {
  final SupabaseService _supabaseService = SupabaseService.instance;
  
  SupabaseClient get _client => _supabaseService.client;
  String get _bucketName => 'audio-files';
  String get _tableName => 'audio_files';

  @override
  Future<String> uploadAudioFile(String localFilePath, String ideaId) async {
    try {
      AppLogger.info('Uploading audio file for idea: $ideaId');
      
      final file = File(localFilePath);
      if (!await file.exists()) {
        throw AppError.storage(
          message: 'Audio file not found',
          details: 'Local file does not exist: $localFilePath',
        );
      }

      final userId = _supabaseService.currentUser?.id;
      if (userId == null) {
        throw AppError.authentication(
          message: 'User not authenticated',
          details: 'Cannot upload file without authentication',
        );
      }

      // Generate unique file path
      final fileName = FileUtils.generateAudioFileName();
      final remotePath = '$userId/$ideaId/$fileName';

      // Read file bytes
      final fileBytes = await file.readAsBytes();
      
      // Upload to Supabase Storage
      await _client.storage
          .from(_bucketName)
          .uploadBinary(remotePath, fileBytes);

      AppLogger.info('Audio file uploaded successfully: $remotePath');
      return remotePath;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to upload audio file', e, stackTrace);
      if (e is AppError) rethrow;
      throw AppError.storage(
        message: 'Failed to upload audio file',
        details: e.toString(),
      );
    }
  }

  @override
  Future<Uint8List?> downloadAudioFile(String filePath) async {
    try {
      AppLogger.info('Downloading audio file: $filePath');
      
      final response = await _client.storage
          .from(_bucketName)
          .download(filePath);

      AppLogger.info('Audio file downloaded successfully');
      return response;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to download audio file', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to download audio file',
        details: e.toString(),
      );
    }
  }

  @override
  Future<void> deleteAudioFile(String filePath) async {
    try {
      AppLogger.info('Deleting audio file: $filePath');
      
      await _client.storage
          .from(_bucketName)
          .remove([filePath]);

      AppLogger.info('Audio file deleted successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to delete audio file', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to delete audio file',
        details: e.toString(),
      );
    }
  }

  @override
  Future<AudioFileMetadata> saveAudioMetadata(AudioFileMetadata metadata) async {
    try {
      AppLogger.info('Saving audio metadata for idea: ${metadata.ideaId}');
      
      final response = await _client
          .from(_tableName)
          .insert(metadata.toJson())
          .select()
          .single();

      final savedMetadata = AudioFileMetadata.fromJson(response);
      AppLogger.info('Audio metadata saved successfully');
      return savedMetadata;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to save audio metadata', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to save audio metadata',
        details: e.toString(),
      );
    }
  }

  @override
  Future<AudioFileMetadata?> getAudioMetadata(String ideaId) async {
    try {
      AppLogger.info('Fetching audio metadata for idea: $ideaId');
      
      final response = await _client
          .from(_tableName)
          .select()
          .eq('idea_id', ideaId)
          .maybeSingle();

      if (response == null) {
        AppLogger.info('No audio metadata found for idea: $ideaId');
        return null;
      }

      final metadata = AudioFileMetadata.fromJson(response);
      AppLogger.info('Audio metadata fetched successfully');
      return metadata;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch audio metadata', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch audio metadata',
        details: e.toString(),
      );
    }
  }

  @override
  Future<void> deleteAudioMetadata(String ideaId) async {
    try {
      AppLogger.info('Deleting audio metadata for idea: $ideaId');
      
      await _client
          .from(_tableName)
          .delete()
          .eq('idea_id', ideaId);

      AppLogger.info('Audio metadata deleted successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to delete audio metadata', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to delete audio metadata',
        details: e.toString(),
      );
    }
  }

  @override
  Future<String> getSignedUrl(String filePath, {Duration? expiresIn}) async {
    try {
      AppLogger.info('Getting signed URL for: $filePath');
      
      final expiresInSeconds = (expiresIn ?? const Duration(hours: 1)).inSeconds;
      
      final signedUrl = await _client.storage
          .from(_bucketName)
          .createSignedUrl(filePath, expiresInSeconds);

      AppLogger.info('Signed URL created successfully');
      return signedUrl;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to create signed URL', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to create signed URL',
        details: e.toString(),
      );
    }
  }

  // Additional utility methods
  Future<void> uploadAndSaveAudioFile(
    String localFilePath, 
    String ideaId, 
    {int? duration}
  ) async {
    try {
      AppLogger.info('Uploading and saving audio file for idea: $ideaId');
      
      // Get file information
      final file = File(localFilePath);
      final fileSize = await file.length();
      final mimeType = FileUtils.getMimeType(localFilePath);
      
      // Upload file
      final remotePath = await uploadAudioFile(localFilePath, ideaId);
      
      // Save metadata
      final metadata = AudioFileMetadata(
        id: '', // Will be generated by database
        ideaId: ideaId,
        filePath: remotePath,
        fileSize: fileSize,
        duration: duration,
        mimeType: mimeType,
        createdAt: DateTime.now(),
      );
      
      await saveAudioMetadata(metadata);
      
      AppLogger.info('Audio file uploaded and metadata saved successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to upload and save audio file', e, stackTrace);
      rethrow;
    }
  }

  Future<void> deleteAudioFileAndMetadata(String ideaId) async {
    try {
      AppLogger.info('Deleting audio file and metadata for idea: $ideaId');
      
      // Get metadata to find file path
      final metadata = await getAudioMetadata(ideaId);
      
      if (metadata != null) {
        // Delete file from storage
        await deleteAudioFile(metadata.filePath);
        
        // Delete metadata
        await deleteAudioMetadata(ideaId);
      }
      
      AppLogger.info('Audio file and metadata deleted successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to delete audio file and metadata', e, stackTrace);
      rethrow;
    }
  }

  Future<List<AudioFileMetadata>> getAllAudioMetadata() async {
    try {
      AppLogger.info('Fetching all audio metadata');
      
      final response = await _client
          .from(_tableName)
          .select()
          .order('created_at', ascending: false);

      final metadataList = (response as List)
          .map((json) => AudioFileMetadata.fromJson(json))
          .toList();

      AppLogger.info('Fetched ${metadataList.length} audio metadata records');
      return metadataList;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch all audio metadata', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch audio metadata',
        details: e.toString(),
      );
    }
  }

  Future<int> getTotalAudioStorageUsed() async {
    try {
      AppLogger.info('Calculating total audio storage used');
      
      final metadataList = await getAllAudioMetadata();
      final totalBytes = metadataList
          .where((metadata) => metadata.fileSize != null)
          .fold<int>(0, (sum, metadata) => sum + metadata.fileSize!);

      AppLogger.info('Total audio storage used: ${FileUtils.formatFileSize(totalBytes)}');
      return totalBytes;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to calculate total storage used', e, stackTrace);
      return 0;
    }
  }
}