import '../models/idea.dart';
import '../models/prd.dart';
import '../models/implementation_guide.dart';
import '../services/idea_analysis_service.dart';
import '../utils/logger.dart';

/// Service for regenerating content (PRD and Implementation Guide) from edited transcripts
class ContentRegenerationService {
  static ContentRegenerationService? _instance;
  static ContentRegenerationService get instance => _instance ??= ContentRegenerationService._();
  
  ContentRegenerationService._();

  final IdeaAnalysisService _analysisService = IdeaAnalysisService.instance;

  /// Regenerates PRD and Implementation Guide from updated transcript
  Future<RegenerationResult> regenerateContent({
    required Idea originalIdea,
    required String updatedTranscript,
    bool regeneratePRD = true,
    bool regenerateGuide = true,
  }) async {
    try {
      AppLogger.info('Starting content regeneration for idea: ${originalIdea.id}');
      
      // Create updated idea with new transcript
      final updatedIdea = originalIdea.copyWith(
        transcript: updatedTranscript,
        updatedAt: DateTime.now(),
      );

      PRD? newPRD;
      ImplementationGuide? newGuide;
      
      // Regenerate PRD if requested
      if (regeneratePRD) {
        AppLogger.info('Regenerating PRD...');
        newPRD = await _analysisService.generatePRD(
          transcript: updatedTranscript,
          ideaTitle: originalIdea.title,
          existingSummary: originalIdea.summary,
        );
        AppLogger.info('PRD regenerated successfully');
      }

      // Regenerate Implementation Guide if requested
      if (regenerateGuide) {
        AppLogger.info('Regenerating Implementation Guide...');
        // Need PRD to generate implementation guide
        final prdToUse = newPRD ?? originalIdea.prd;
        if (prdToUse != null) {
          newGuide = await _analysisService.generateImplementationGuide(
            transcript: updatedTranscript,
            prd: prdToUse,
          );
          AppLogger.info('Implementation Guide regenerated successfully');
        } else {
          AppLogger.warning('Cannot regenerate Implementation Guide without PRD');
        }
      }

      // Create final updated idea
      final finalIdea = updatedIdea.copyWith(
        prd: newPRD ?? originalIdea.prd,
        implementationGuide: newGuide ?? originalIdea.implementationGuide,
        status: IdeaStatus.completed,
      );

      return RegenerationResult(
        success: true,
        updatedIdea: finalIdea,
        regeneratedPRD: newPRD,
        regeneratedGuide: newGuide,
      );
      
    } catch (e, stackTrace) {
      AppLogger.error('Failed to regenerate content', e, stackTrace);
      return RegenerationResult(
        success: false,
        error: e.toString(),
      );
    }
  }

  /// Regenerates only the PRD from updated transcript
  Future<RegenerationResult> regeneratePRD({
    required Idea originalIdea,
    required String updatedTranscript,
  }) async {
    return regenerateContent(
      originalIdea: originalIdea,
      updatedTranscript: updatedTranscript,
      regeneratePRD: true,
      regenerateGuide: false,
    );
  }

  /// Regenerates only the Implementation Guide from updated transcript
  Future<RegenerationResult> regenerateImplementationGuide({
    required Idea originalIdea,
    required String updatedTranscript,
  }) async {
    return regenerateContent(
      originalIdea: originalIdea,
      updatedTranscript: updatedTranscript,
      regeneratePRD: false,
      regenerateGuide: true,
    );
  }

  /// Validates if regeneration is needed based on transcript changes
  bool shouldRegenerate(String originalTranscript, String updatedTranscript) {
    // Remove extra whitespace and normalize
    final normalizedOriginal = originalTranscript.trim().replaceAll(RegExp(r'\s+'), ' ');
    final normalizedUpdated = updatedTranscript.trim().replaceAll(RegExp(r'\s+'), ' ');
    
    // Check if there are meaningful changes (more than 5% difference)
    final similarity = _calculateSimilarity(normalizedOriginal, normalizedUpdated);
    return similarity < 0.95; // Regenerate if less than 95% similar
  }

  /// Calculates similarity between two strings using simple character-based comparison
  double _calculateSimilarity(String str1, String str2) {
    if (str1 == str2) return 1.0;
    if (str1.isEmpty || str2.isEmpty) return 0.0;
    
    final maxLength = str1.length > str2.length ? str1.length : str2.length;
    final minLength = str1.length < str2.length ? str1.length : str2.length;
    
    int matches = 0;
    for (int i = 0; i < minLength; i++) {
      if (str1[i] == str2[i]) {
        matches++;
      }
    }
    
    return matches / maxLength;
  }

  /// Estimates regeneration time based on content length
  Duration estimateRegenerationTime(String transcript, {bool includePRD = true, bool includeGuide = true}) {
    final baseTime = Duration(seconds: 10); // Base processing time
    final wordCount = transcript.split(' ').length;
    final wordProcessingTime = Duration(milliseconds: wordCount * 50); // 50ms per word
    
    var totalTime = baseTime + wordProcessingTime;
    
    if (includePRD) {
      totalTime += Duration(seconds: 15); // Additional time for PRD generation
    }
    
    if (includeGuide) {
      totalTime += Duration(seconds: 20); // Additional time for guide generation
    }
    
    return totalTime;
  }
}

/// Result of content regeneration operation
class RegenerationResult {
  final bool success;
  final Idea? updatedIdea;
  final PRD? regeneratedPRD;
  final ImplementationGuide? regeneratedGuide;
  final String? error;

  const RegenerationResult({
    required this.success,
    this.updatedIdea,
    this.regeneratedPRD,
    this.regeneratedGuide,
    this.error,
  });

  bool get hasPRD => regeneratedPRD != null;
  bool get hasGuide => regeneratedGuide != null;
  bool get hasError => error != null;
}

/// Configuration for regeneration process
class RegenerationConfig {
  final bool preserveOriginalVersions;
  final bool showProgressIndicator;
  final bool autoSaveOnCompletion;
  final Duration timeout;

  const RegenerationConfig({
    this.preserveOriginalVersions = true,
    this.showProgressIndicator = true,
    this.autoSaveOnCompletion = true,
    this.timeout = const Duration(minutes: 5),
  });
}

/// Progress tracking for regeneration process
class RegenerationProgress {
  final String stage;
  final double progress; // 0.0 to 1.0
  final String? message;
  final Duration? estimatedTimeRemaining;

  const RegenerationProgress({
    required this.stage,
    required this.progress,
    this.message,
    this.estimatedTimeRemaining,
  });

  static const RegenerationProgress analyzing = RegenerationProgress(
    stage: 'analyzing',
    progress: 0.1,
    message: 'Analyzing transcript changes...',
  );

  static const RegenerationProgress generatingPRD = RegenerationProgress(
    stage: 'generating_prd',
    progress: 0.4,
    message: 'Generating Product Requirements Document...',
  );

  static const RegenerationProgress generatingGuide = RegenerationProgress(
    stage: 'generating_guide',
    progress: 0.7,
    message: 'Creating Implementation Guide...',
  );

  static const RegenerationProgress completing = RegenerationProgress(
    stage: 'completing',
    progress: 0.9,
    message: 'Finalizing updates...',
  );

  static const RegenerationProgress completed = RegenerationProgress(
    stage: 'completed',
    progress: 1.0,
    message: 'Content regeneration completed successfully!',
  );
}
