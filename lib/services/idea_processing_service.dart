import '../models/idea.dart';
import '../utils/logger.dart';
import '../utils/app_error.dart';

import 'idea_analysis_service.dart';


/// Orchestrates the complete idea processing workflow from audio to PRD and implementation guide
class IdeaProcessingService {
  static IdeaProcessingService? _instance;
  static IdeaProcessingService get instance => _instance ??= IdeaProcessingService._();
  
  IdeaProcessingService._();

  final IdeaAnalysisService _analysisService = IdeaAnalysisService.instance;
  // Note: These services need to be implemented as singletons
  // final WhisperTranscriptionService _transcriptionService = WhisperTranscriptionService.instance;
  // final IdeaRepository _ideaRepository = IdeaRepository.instance;

  /// Process a complete idea from audio file to PRD and implementation guide
  /// TODO: Implement when WhisperTranscriptionService and IdeaRepository are ready
  /*
  Future<Idea> processCompleteIdea({
    required String audioFilePath,
    required String userId,
    List<String>? categoryIds,
    String? targetPlatform,
    List<String>? preferredTechnologies,
    Function(IdeaStatus status, String message)? onStatusUpdate,
  }) async {
    Idea? idea;
    
    try {
      AppLogger.info('Starting complete idea processing for audio: $audioFilePath');
      
      // Step 1: Create initial idea record
      onStatusUpdate?.call(IdeaStatus.transcribing, 'Transcribing audio...');
      
      idea = await _createInitialIdea(
        audioFilePath: audioFilePath,
        userId: userId,
        categoryIds: categoryIds ?? [],
      );

      // Step 2: Transcribe audio
      final transcript = await _transcriptionService.transcribeAudio(audioFilePath);
      
      // Step 3: Generate title and summary
      onStatusUpdate?.call(IdeaStatus.analyzing, 'Analyzing transcript...');
      
      final title = await _analysisService.generateTitle(transcript: transcript);
      final summary = await _analysisService.generateSummary(transcript: transcript);
      
      // Update idea with transcript, title, and summary
      idea = idea.copyWith(
        title: title,
        transcript: transcript,
        summary: summary,
        status: IdeaStatus.generating,
      );
      
      await _ideaRepository.updateIdea(idea);
      
      // Step 4: Generate PRD
      onStatusUpdate?.call(IdeaStatus.generating, 'Generating Product Requirements Document...');
      
      final prd = await _analysisService.generatePRD(
        transcript: transcript,
        ideaTitle: title,
        existingSummary: summary,
      );
      
      // Update idea with PRD
      idea = idea.copyWith(prd: prd);
      await _ideaRepository.updateIdea(idea);
      
      // Step 5: Generate Implementation Guide
      onStatusUpdate?.call(IdeaStatus.generating, 'Generating Implementation Guide...');
      
      final implementationGuide = await _analysisService.generateImplementationGuide(
        transcript: transcript,
        prd: prd,
        targetPlatform: targetPlatform,
        preferredTechnologies: preferredTechnologies,
      );
      
      // Final update with complete data
      idea = idea.copyWith(
        implementationGuide: implementationGuide,
        status: IdeaStatus.completed,
      );
      
      await _ideaRepository.updateIdea(idea);
      
      onStatusUpdate?.call(IdeaStatus.completed, 'Idea processing completed successfully!');
      
      AppLogger.info('Complete idea processing finished successfully');
      return idea;
      
    } catch (e, stackTrace) {
      AppLogger.error('Complete idea processing failed', e, stackTrace);
      
      // Update idea status to error if we have an idea record
      if (idea != null) {
        try {
          idea = idea.copyWith(status: IdeaStatus.error);
          await _ideaRepository.updateIdea(idea);
        } catch (updateError) {
          AppLogger.error('Failed to update idea status to error', updateError);
        }
      }
      
      onStatusUpdate?.call(IdeaStatus.error, 'Processing failed: ${e.toString()}');
      
      if (e is AppError) rethrow;
      throw AppError.aiProcessing(
        message: 'Idea processing failed',
        details: e.toString(),
      );
    }
  }

  /// Process only transcription and basic analysis (title, summary)
  Future<Idea> processBasicIdea({
    required String audioFilePath,
    required String userId,
    List<String>? categoryIds,
    Function(IdeaStatus status, String message)? onStatusUpdate,
  }) async {
    Idea? idea;
    
    try {
      AppLogger.info('Starting basic idea processing for audio: $audioFilePath');
      
      // Step 1: Create initial idea record
      onStatusUpdate?.call(IdeaStatus.transcribing, 'Transcribing audio...');
      
      idea = await _createInitialIdea(
        audioFilePath: audioFilePath,
        userId: userId,
        categoryIds: categoryIds ?? [],
      );

      // Step 2: Transcribe audio
      final transcript = await _transcriptionService.transcribeAudio(audioFilePath);
      
      // Step 3: Generate title and summary
      onStatusUpdate?.call(IdeaStatus.analyzing, 'Analyzing transcript...');
      
      final title = await _analysisService.generateTitle(transcript: transcript);
      final summary = await _analysisService.generateSummary(transcript: transcript);
      
      // Update idea with transcript, title, and summary
      idea = idea.copyWith(
        title: title,
        transcript: transcript,
        summary: summary,
        status: IdeaStatus.draft, // Keep as draft for manual PRD generation later
      );
      
      await _ideaRepository.updateIdea(idea);
      
      onStatusUpdate?.call(IdeaStatus.draft, 'Basic processing completed!');
      
      AppLogger.info('Basic idea processing finished successfully');
      return idea;
      
    } catch (e, stackTrace) {
      AppLogger.error('Basic idea processing failed', e, stackTrace);
      
      // Update idea status to error if we have an idea record
      if (idea != null) {
        try {
          idea = idea.copyWith(status: IdeaStatus.error);
          await _ideaRepository.updateIdea(idea);
        } catch (updateError) {
          AppLogger.error('Failed to update idea status to error', updateError);
        }
      }
      
      onStatusUpdate?.call(IdeaStatus.error, 'Processing failed: ${e.toString()}');
      
      if (e is AppError) rethrow;
      throw AppError.aiProcessing(
        message: 'Basic idea processing failed',
        details: e.toString(),
      );
    }
  }

  /// Generate PRD for an existing idea
  Future<Idea> generatePRDForIdea({
    required Idea idea,
    Function(String message)? onStatusUpdate,
  }) async {
    try {
      AppLogger.info('Generating PRD for existing idea: ${idea.title}');
      
      onStatusUpdate?.call('Generating Product Requirements Document...');
      
      final prd = await _analysisService.generatePRD(
        transcript: idea.transcript,
        ideaTitle: idea.title,
        existingSummary: idea.summary,
      );
      
      final updatedIdea = idea.copyWith(
        prd: prd,
        status: idea.hasImplementationGuide ? IdeaStatus.completed : IdeaStatus.generating,
      );
      
      await _ideaRepository.updateIdea(updatedIdea);
      
      onStatusUpdate?.call('PRD generated successfully!');
      
      AppLogger.info('PRD generation completed for idea: ${idea.title}');
      return updatedIdea;
      
    } catch (e, stackTrace) {
      AppLogger.error('PRD generation failed for idea: ${idea.title}', e, stackTrace);
      
      if (e is AppError) rethrow;
      throw AppError.aiProcessing(
        message: 'Failed to generate PRD',
        details: e.toString(),
      );
    }
  }

  /// Generate implementation guide for an existing idea with PRD
  Future<Idea> generateImplementationGuideForIdea({
    required Idea idea,
    String? targetPlatform,
    List<String>? preferredTechnologies,
    Function(String message)? onStatusUpdate,
  }) async {
    try {
      if (idea.prd == null) {
        throw AppError.aiProcessing(
          message: 'Cannot generate implementation guide',
          details: 'PRD must be generated first',
        );
      }
      
      AppLogger.info('Generating implementation guide for idea: ${idea.title}');
      
      onStatusUpdate?.call('Generating Implementation Guide...');
      
      final implementationGuide = await _analysisService.generateImplementationGuide(
        transcript: idea.transcript,
        prd: idea.prd!,
        targetPlatform: targetPlatform,
        preferredTechnologies: preferredTechnologies,
      );
      
      final updatedIdea = idea.copyWith(
        implementationGuide: implementationGuide,
        status: IdeaStatus.completed,
      );
      
      await _ideaRepository.updateIdea(updatedIdea);
      
      onStatusUpdate?.call('Implementation guide generated successfully!');
      
      AppLogger.info('Implementation guide generation completed for idea: ${idea.title}');
      return updatedIdea;
      
    } catch (e, stackTrace) {
      AppLogger.error('Implementation guide generation failed for idea: ${idea.title}', e, stackTrace);
      
      if (e is AppError) rethrow;
      throw AppError.aiProcessing(
        message: 'Failed to generate implementation guide',
        details: e.toString(),
      );
    }
  }

  /// Regenerate PRD and implementation guide for an existing idea
  Future<Idea> regenerateContentForIdea({
    required Idea idea,
    String? targetPlatform,
    List<String>? preferredTechnologies,
    Function(String message)? onStatusUpdate,
  }) async {
    try {
      AppLogger.info('Regenerating content for idea: ${idea.title}');
      
      // Update status to generating
      var updatedIdea = idea.copyWith(status: IdeaStatus.generating);
      await _ideaRepository.updateIdea(updatedIdea);
      
      // Regenerate PRD
      onStatusUpdate?.call('Regenerating Product Requirements Document...');
      updatedIdea = await generatePRDForIdea(
        idea: updatedIdea,
        onStatusUpdate: onStatusUpdate,
      );
      
      // Regenerate implementation guide
      onStatusUpdate?.call('Regenerating Implementation Guide...');
      updatedIdea = await generateImplementationGuideForIdea(
        idea: updatedIdea,
        targetPlatform: targetPlatform,
        preferredTechnologies: preferredTechnologies,
        onStatusUpdate: onStatusUpdate,
      );
      
      onStatusUpdate?.call('Content regeneration completed successfully!');
      
      AppLogger.info('Content regeneration completed for idea: ${idea.title}');
      return updatedIdea;
      
    } catch (e, stackTrace) {
      AppLogger.error('Content regeneration failed for idea: ${idea.title}', e, stackTrace);
      
      // Update status back to error
      try {
        final errorIdea = idea.copyWith(status: IdeaStatus.error);
        await _ideaRepository.updateIdea(errorIdea);
      } catch (updateError) {
        AppLogger.error('Failed to update idea status to error', updateError);
      }
      
      if (e is AppError) rethrow;
      throw AppError.aiProcessing(
        message: 'Failed to regenerate content',
        details: e.toString(),
      );
    }
  }

  Future<Idea> _createInitialIdea({
    required String audioFilePath,
    required String userId,
    required List<String> categoryIds,
  }) async {
    final now = DateTime.now();
    
    final idea = Idea(
      id: '', // Will be set by repository
      title: 'Processing...', // Temporary title
      transcript: '', // Will be filled after transcription
      summary: '', // Will be filled after analysis
      categoryIds: categoryIds,
      audioFilePath: audioFilePath,
      status: IdeaStatus.transcribing,
      createdAt: now,
      updatedAt: now,
      userId: userId,
    );
    
    // return await _ideaRepository.createIdea(idea);
    // TODO: Implement when IdeaRepository is ready
    throw UnimplementedError('IdeaRepository not implemented yet');
  }
  */
  
  /// Regenerate PRD and implementation guide for an existing idea
  /// TODO: Implement when services are ready
  Future<Idea> regenerateContentForIdea({
    required Idea idea,
    String? targetPlatform,
    List<String>? preferredTechnologies,
    Function(String message)? onStatusUpdate,
  }) async {
    throw UnimplementedError('regenerateContentForIdea not implemented yet');
  }

  /// Generate PRD for an existing idea
  /// TODO: Implement when services are ready
  Future<Idea> generatePRDForIdea({
    required Idea idea,
    Function(String message)? onStatusUpdate,
  }) async {
    throw UnimplementedError('generatePRDForIdea not implemented yet');
  }

  /// Generate implementation guide for an existing idea with PRD
  /// TODO: Implement when services are ready
  Future<Idea> generateImplementationGuideForIdea({
    required Idea idea,
    String? targetPlatform,
    List<String>? preferredTechnologies,
    Function(String message)? onStatusUpdate,
  }) async {
    throw UnimplementedError('generateImplementationGuideForIdea not implemented yet');
  }

  /// Placeholder method until services are implemented
  Future<void> placeholder() async {
    throw UnimplementedError('Service methods not implemented yet');
  }
}