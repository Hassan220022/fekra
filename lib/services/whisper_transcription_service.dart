import 'dart:io';
import '../models/transcription_result.dart';
import '../utils/logger.dart';
import '../utils/app_error.dart';
import '../utils/file_utils.dart';
import '../constants/app_constants.dart';
import 'openai_service.dart';

abstract class WhisperTranscriptionService {
  Future<TranscriptionResult> transcribeAudio(String audioFilePath);
  Future<TranscriptionResult> retryTranscription(String audioFilePath);
  Future<String> prepareAudioForWhisper(String audioFilePath);
  Future<bool> isAudioFormatSupported(String audioFilePath);
}

class WhisperTranscriptionServiceImpl implements WhisperTranscriptionService {
  final OpenAIService _openAIService = OpenAIService.instance;

  @override
  Future<TranscriptionResult> transcribeAudio(String audioFilePath) async {
    final startTime = DateTime.now();
    
    try {
      AppLogger.info('Starting Whisper transcription for: $audioFilePath');
      
      // Validate audio file
      await _validateAudioFile(audioFilePath);
      
      // Prepare audio file for Whisper (convert format if needed)
      final preparedFilePath = await prepareAudioForWhisper(audioFilePath);
      
      // Get file duration for confidence calculation
      final duration = await _getAudioDuration(preparedFilePath);
      
      // Transcribe using OpenAI Whisper
      final transcriptionText = await _openAIService.transcribeAudio(preparedFilePath);
      
      // Clean up temporary file if it was created
      if (preparedFilePath != audioFilePath) {
        await FileUtils.deleteFile(preparedFilePath);
      }
      
      // Calculate confidence based on transcription quality
      final confidence = _calculateConfidence(transcriptionText, duration);
      
      final result = TranscriptionResult.success(
        text: transcriptionText,
        confidence: confidence,
        duration: duration,
      );
      
      final processingTime = DateTime.now().difference(startTime);
      AppLogger.info('Whisper transcription completed in ${processingTime.inSeconds}s');
      
      return result;
    } catch (e, stackTrace) {
      AppLogger.error('Whisper transcription failed', e, stackTrace);
      
      // Clean up temporary file if it exists
      try {
        final preparedFilePath = await prepareAudioForWhisper(audioFilePath);
        if (preparedFilePath != audioFilePath) {
          await FileUtils.deleteFile(preparedFilePath);
        }
      } catch (_) {
        // Ignore cleanup errors
      }
      
      if (e is AppError) {
        return TranscriptionResult.failure(errorMessage: e.message);
      } else {
        return TranscriptionResult.failure(
          errorMessage: 'Transcription failed: ${e.toString()}',
        );
      }
    }
  }

  @override
  Future<TranscriptionResult> retryTranscription(String audioFilePath) async {
    AppLogger.info('Retrying Whisper transcription for: $audioFilePath');
    
    // Add a small delay before retry
    await Future.delayed(const Duration(seconds: 2));
    
    return transcribeAudio(audioFilePath);
  }

  @override
  Future<String> prepareAudioForWhisper(String audioFilePath) async {
    try {
      AppLogger.info('Preparing audio file for Whisper: $audioFilePath');
      
      final file = File(audioFilePath);
      if (!await file.exists()) {
        throw AppError.transcription(
          message: 'Audio file not found',
          details: 'File does not exist: $audioFilePath',
        );
      }

      // Check if format is already supported
      if (await isAudioFormatSupported(audioFilePath)) {
        AppLogger.info('Audio format already supported, no conversion needed');
        return audioFilePath;
      }

      // For now, we'll assume the recording service already produces compatible formats
      // In a full implementation, you might want to add audio conversion here
      // using packages like ffmpeg_kit_flutter
      
      AppLogger.info('Audio file prepared successfully');
      return audioFilePath;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to prepare audio file', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<bool> isAudioFormatSupported(String audioFilePath) async {
    try {
      final extension = FileUtils.getFileExtension(audioFilePath).toLowerCase();
      final isSupported = AppConstants.supportedAudioFormats.contains(extension);
      
      AppLogger.info('Audio format $extension supported: $isSupported');
      return isSupported;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to check audio format support', e, stackTrace);
      return false;
    }
  }

  // Private helper methods
  Future<void> _validateAudioFile(String audioFilePath) async {
    final file = File(audioFilePath);
    
    // Check if file exists
    if (!await file.exists()) {
      throw AppError.transcription(
        message: 'Audio file not found',
        details: 'File does not exist: $audioFilePath',
      );
    }

    // Check file size
    final fileSize = await file.length();
    if (fileSize == 0) {
      throw AppError.transcription(
        message: 'Audio file is empty',
        details: 'File size is 0 bytes',
      );
    }

    if (fileSize > AppConstants.maxAudioFileSizeMB * 1024 * 1024) {
      throw AppError.transcription(
        message: 'Audio file too large',
        details: 'File size ${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB exceeds ${AppConstants.maxAudioFileSizeMB}MB limit',
      );
    }

    // Check if format is supported
    if (!await isAudioFormatSupported(audioFilePath)) {
      final extension = FileUtils.getFileExtension(audioFilePath);
      throw AppError.transcription(
        message: 'Unsupported audio format',
        details: 'Format .$extension is not supported. Supported formats: ${AppConstants.supportedAudioFormats.join(', ')}',
      );
    }

    AppLogger.info('Audio file validation passed');
  }

  Future<Duration> _getAudioDuration(String audioFilePath) async {
    try {
      // For now, we'll estimate duration based on file size
      // In a full implementation, you might want to use a package like
      // flutter_ffmpeg to get actual audio duration
      
      final fileSize = await FileUtils.getFileSize(audioFilePath);
      
      // Rough estimation: assume 128kbps bitrate
      // Duration (seconds) = (file size in bits) / (bitrate in bits per second)
      final estimatedSeconds = (fileSize * 8) / (128 * 1000);
      
      final duration = Duration(seconds: estimatedSeconds.round());
      AppLogger.info('Estimated audio duration: ${duration.inSeconds}s');
      
      return duration;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to get audio duration', e, stackTrace);
      // Return a default duration if we can't calculate it
      return const Duration(seconds: 30);
    }
  }

  double _calculateConfidence(String transcriptionText, Duration duration) {
    try {
      // Calculate confidence based on various factors
      double confidence = 0.8; // Base confidence for Whisper
      
      // Factor 1: Text length vs duration ratio
      final wordsPerMinute = (transcriptionText.split(' ').length / duration.inMinutes);
      if (wordsPerMinute > 50 && wordsPerMinute < 200) {
        confidence += 0.1; // Reasonable speaking pace
      } else if (wordsPerMinute < 20 || wordsPerMinute > 300) {
        confidence -= 0.2; // Unusually slow or fast
      }
      
      // Factor 2: Text quality indicators
      if (transcriptionText.length > 10) {
        confidence += 0.05; // Not too short
      }
      
      if (transcriptionText.contains('.') || transcriptionText.contains('!') || transcriptionText.contains('?')) {
        confidence += 0.05; // Contains sentence endings
      }
      
      // Factor 3: Check for common transcription artifacts
      final lowerText = transcriptionText.toLowerCase();
      if (lowerText.contains('um') || lowerText.contains('uh') || lowerText.contains('...')) {
        confidence -= 0.05; // Contains hesitations or artifacts
      }
      
      // Clamp confidence between 0.0 and 1.0
      confidence = confidence.clamp(0.0, 1.0);
      
      AppLogger.info('Calculated transcription confidence: ${(confidence * 100).toStringAsFixed(1)}%');
      return confidence;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to calculate confidence', e, stackTrace);
      return 0.7; // Default confidence
    }
  }

  // Utility method to get transcription statistics
  Map<String, dynamic> getTranscriptionStats(TranscriptionResult result) {
    final wordCount = result.text.split(' ').length;
    final characterCount = result.text.length;
    final wordsPerMinute = result.duration.inMinutes > 0 
        ? (wordCount / result.duration.inMinutes).round()
        : 0;
    
    return {
      'wordCount': wordCount,
      'characterCount': characterCount,
      'wordsPerMinute': wordsPerMinute,
      'confidence': result.confidence,
      'duration': result.duration.inSeconds,
      'isHighConfidence': result.isHighConfidence,
      'isLowConfidence': result.isLowConfidence,
    };
  }

  // Method to validate transcription quality
  bool isTranscriptionQualityGood(TranscriptionResult result) {
    if (!result.isSuccess) return false;
    if (result.isLowConfidence) return false;
    if (result.text.length < 10) return false;
    
    final stats = getTranscriptionStats(result);
    final wordsPerMinute = stats['wordsPerMinute'] as int;
    
    // Check if speaking pace is reasonable
    if (wordsPerMinute < 20 || wordsPerMinute > 300) return false;
    
    return true;
  }
}