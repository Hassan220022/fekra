import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../utils/env_config.dart';
import '../utils/logger.dart';
import '../utils/app_error.dart';

class OpenAIService {
  static OpenAIService? _instance;
  static OpenAIService get instance => _instance ??= OpenAIService._();
  
  OpenAIService._();

  Dio? _dio;
  
  bool get isAvailable => _dio != null && EnvConfig.openAIApiKey.isNotEmpty;
  
  void initialize() {
    final apiKey = EnvConfig.openAIApiKey;
    
    if (apiKey.isEmpty) {
      AppLogger.info('OpenAI Service: No API key provided, AI features will be disabled');
      return;
    }
    
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.openAIBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(minutes: 5),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
    ));

    // Add interceptors for logging
    _dio!.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        AppLogger.logApiCall(options.path, options.method);
        handler.next(options);
      },
      onResponse: (response, handler) {
        AppLogger.logApiResponse(response.requestOptions.path, response.statusCode ?? 0);
        handler.next(response);
      },
      onError: (error, handler) {
        AppLogger.error('OpenAI API Error: ${error.message}', error);
        handler.next(error);
      },
    ));

    AppLogger.info('OpenAI Service initialized');
  }

  // Transcribe audio using Whisper API
  Future<String> transcribeAudio(String audioFilePath) async {
    if (!isAvailable) {
      throw AppError.transcription(
        message: 'OpenAI service not available',
        details: 'OpenAI API key is not configured. Please add OPENAI_API_KEY to your .env file.',
      );
    }

    try {
      AppLogger.info('Starting Whisper transcription for: $audioFilePath');
      
      final file = File(audioFilePath);
      if (!await file.exists()) {
        throw AppError.transcription(
          message: 'Audio file not found',
          details: 'File does not exist: $audioFilePath',
        );
      }

      // Check file size (Whisper has 25MB limit)
      final fileSize = await file.length();
      if (fileSize > AppConstants.maxAudioFileSizeMB * 1024 * 1024) {
        throw AppError.transcription(
          message: 'Audio file too large',
          details: 'File size ${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB exceeds 25MB limit',
        );
      }

      // Prepare form data
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          audioFilePath,
          filename: file.path.split('/').last,
        ),
        'model': 'whisper-1',
        'language': 'en', // Can be made configurable
        'response_format': 'json',
        'temperature': 0.0, // For more consistent results
      });

      // Make API request
      final response = await _dio!.post(
        AppConstants.whisperEndpoint,
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200) {
        final responseData = response.data as Map<String, dynamic>;
        final transcription = responseData['text'] as String?;
        
        if (transcription == null || transcription.isEmpty) {
          throw AppError.transcription(
            message: 'Empty transcription result',
            details: 'Whisper API returned empty text',
          );
        }

        AppLogger.info('Whisper transcription completed successfully');
        return transcription.trim();
      } else {
        throw AppError.transcription(
          message: 'Whisper API request failed',
          details: 'Status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      AppLogger.error('Whisper API request failed', e);
      
      if (e.type == DioExceptionType.connectionTimeout) {
        throw AppError.network(
          message: 'Connection timeout',
          details: 'Request to Whisper API timed out',
        );
      } else if (e.type == DioExceptionType.receiveTimeout) {
        throw AppError.transcription(
          message: 'Transcription timeout',
          details: 'Whisper API took too long to respond',
        );
      } else if (e.response?.statusCode == 429) {
        throw AppError.transcription(
          message: 'Rate limit exceeded',
          details: 'Too many requests to OpenAI API',
        );
      } else if (e.response?.statusCode == 401) {
        throw AppError.transcription(
          message: 'Authentication failed',
          details: 'Invalid OpenAI API key',
        );
      } else {
        throw AppError.transcription(
          message: 'Transcription failed',
          details: e.message ?? 'Unknown error occurred',
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error during transcription', e, stackTrace);
      if (e is AppError) rethrow;
      throw AppError.transcription(
        message: 'Transcription failed',
        details: e.toString(),
      );
    }
  }

  // Generate chat completion using GPT
  Future<String> generateChatCompletion({
    required String prompt,
    String model = 'gpt-3.5-turbo',
    double temperature = 0.7,
    int maxTokens = 2000,
  }) async {
    if (!isAvailable) {
      throw AppError.aiProcessing(
        message: 'OpenAI service not available',
        details: 'OpenAI API key is not configured. Please add OPENAI_API_KEY to your .env file.',
      );
    }

    try {
      AppLogger.info('Starting GPT chat completion');
      
      final requestData = {
        'model': model,
        'messages': [
          {
            'role': 'user',
            'content': prompt,
          }
        ],
        'temperature': temperature,
        'max_tokens': maxTokens,
      };

      final response = await _dio!.post(
        AppConstants.chatCompletionsEndpoint,
        data: jsonEncode(requestData),
      );

      if (response.statusCode == 200) {
        final responseData = response.data as Map<String, dynamic>;
        final choices = responseData['choices'] as List?;
        
        if (choices == null || choices.isEmpty) {
          throw AppError.aiProcessing(
            message: 'No response from GPT',
            details: 'Empty choices array in response',
          );
        }

        final message = choices[0]['message'] as Map<String, dynamic>?;
        final content = message?['content'] as String?;
        
        if (content == null || content.isEmpty) {
          throw AppError.aiProcessing(
            message: 'Empty GPT response',
            details: 'No content in response message',
          );
        }

        AppLogger.info('GPT chat completion successful');
        return content.trim();
      } else {
        throw AppError.aiProcessing(
          message: 'GPT API request failed',
          details: 'Status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      AppLogger.error('GPT API request failed', e);
      
      if (e.type == DioExceptionType.connectionTimeout) {
        throw AppError.network(
          message: 'Connection timeout',
          details: 'Request to GPT API timed out',
        );
      } else if (e.type == DioExceptionType.receiveTimeout) {
        throw AppError.aiProcessing(
          message: 'GPT processing timeout',
          details: 'GPT API took too long to respond',
        );
      } else if (e.response?.statusCode == 429) {
        throw AppError.aiProcessing(
          message: 'Rate limit exceeded',
          details: 'Too many requests to OpenAI API',
        );
      } else if (e.response?.statusCode == 401) {
        throw AppError.aiProcessing(
          message: 'Authentication failed',
          details: 'Invalid OpenAI API key',
        );
      } else {
        throw AppError.aiProcessing(
          message: 'AI processing failed',
          details: e.message ?? 'Unknown error occurred',
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error during GPT completion', e, stackTrace);
      if (e is AppError) rethrow;
      throw AppError.aiProcessing(
        message: 'AI processing failed',
        details: e.toString(),
      );
    }
  }

  // Check API key validity
  Future<bool> validateApiKey() async {
    if (!isAvailable) {
      AppLogger.info('OpenAI API key validation: not configured');
      return false;
    }

    try {
      AppLogger.info('Validating OpenAI API key');
      
      final response = await _dio!.get('/models');
      final isValid = response.statusCode == 200;
      
      AppLogger.info('OpenAI API key validation: ${isValid ? 'valid' : 'invalid'}');
      return isValid;
    } catch (e) {
      AppLogger.error('OpenAI API key validation failed', e);
      return false;
    }
  }

  // Get available models
  Future<List<String>> getAvailableModels() async {
    if (!isAvailable) {
      AppLogger.info('OpenAI service not available, returning empty models list');
      return [];
    }

    try {
      AppLogger.info('Fetching available OpenAI models');
      
      final response = await _dio!.get('/models');
      
      if (response.statusCode == 200) {
        final responseData = response.data as Map<String, dynamic>;
        final models = responseData['data'] as List?;
        
        if (models != null) {
          final modelIds = models
              .map((model) => model['id'] as String?)
              .where((id) => id != null)
              .cast<String>()
              .toList();
          
          AppLogger.info('Found ${modelIds.length} available models');
          return modelIds;
        }
      }
      
      return [];
    } catch (e) {
      AppLogger.error('Failed to fetch available models', e);
      return [];
    }
  }
}