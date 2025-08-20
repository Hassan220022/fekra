import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../models/prd.dart';
import '../models/implementation_guide.dart';
import '../models/user_story.dart';
import '../models/functional_requirement.dart';
import '../models/technical_architecture.dart';
import '../models/development_roadmap.dart';
import '../models/milestone.dart';
import '../models/shared_enums.dart';
import '../utils/logger.dart';
import '../utils/app_error.dart';
import 'openai_service.dart';

class IdeaAnalysisService {
  static IdeaAnalysisService? _instance;
  static IdeaAnalysisService get instance => _instance ??= IdeaAnalysisService._();
  
  IdeaAnalysisService._();

  final OpenAIService _openAIService = OpenAIService.instance;
  final Uuid _uuid = const Uuid();

  /// Generate a comprehensive PRD from an idea transcript
  Future<PRD> generatePRD({
    required String transcript,
    required String ideaTitle,
    String? existingSummary,
  }) async {
    try {
      AppLogger.info('Starting PRD generation for idea: $ideaTitle');
      
      final prompt = _buildPRDPrompt(
        transcript: transcript,
        ideaTitle: ideaTitle,
        existingSummary: existingSummary,
      );

      final response = await _openAIService.generateChatCompletion(
        prompt: prompt,
        model: 'gpt-4', // Use GPT-4 for better structured output
        temperature: 0.3, // Lower temperature for more consistent structure
        maxTokens: 3000,
      );

      final prd = _parsePRDResponse(response);
      
      AppLogger.info('PRD generation completed successfully');
      return prd;
    } catch (e, stackTrace) {
      AppLogger.error('PRD generation failed', e, stackTrace);
      if (e is AppError) rethrow;
      throw AppError.aiProcessing(
        message: 'Failed to generate PRD',
        details: e.toString(),
      );
    }
  }

  /// Generate an implementation guide from a PRD and transcript
  Future<ImplementationGuide> generateImplementationGuide({
    required String transcript,
    required PRD prd,
    String? targetPlatform,
    List<String>? preferredTechnologies,
  }) async {
    try {
      AppLogger.info('Starting implementation guide generation for: ${prd.title}');
      
      final prompt = _buildImplementationGuidePrompt(
        transcript: transcript,
        prd: prd,
        targetPlatform: targetPlatform ?? 'web',
        preferredTechnologies: preferredTechnologies ?? [],
      );

      final response = await _openAIService.generateChatCompletion(
        prompt: prompt,
        model: 'gpt-4',
        temperature: 0.2, // Even lower temperature for technical accuracy
        maxTokens: 4000,
      );

      final guide = _parseImplementationGuideResponse(response);
      
      AppLogger.info('Implementation guide generation completed successfully');
      return guide;
    } catch (e, stackTrace) {
      AppLogger.error('Implementation guide generation failed', e, stackTrace);
      if (e is AppError) rethrow;
      throw AppError.aiProcessing(
        message: 'Failed to generate implementation guide',
        details: e.toString(),
      );
    }
  }

  /// Generate a concise summary from a transcript
  Future<String> generateSummary({
    required String transcript,
    int maxWords = 100,
  }) async {
    try {
      AppLogger.info('Starting summary generation');
      
      final prompt = '''
You are an expert at creating concise, impactful summaries of product ideas.

Create a $maxWords-word summary of the following idea transcript that captures:
1. The core problem being solved
2. The proposed solution
3. The key value proposition

Transcript:
\"\"\"
$transcript
\"\"\"

Summary (exactly $maxWords words or less):''';

      final response = await _openAIService.generateChatCompletion(
        prompt: prompt,
        model: 'gpt-3.5-turbo',
        temperature: 0.4,
        maxTokens: 200,
      );

      final summary = response.trim();
      
      AppLogger.info('Summary generation completed successfully');
      return summary;
    } catch (e, stackTrace) {
      AppLogger.error('Summary generation failed', e, stackTrace);
      if (e is AppError) rethrow;
      throw AppError.aiProcessing(
        message: 'Failed to generate summary',
        details: e.toString(),
      );
    }
  }

  /// Extract a compelling title from a transcript
  Future<String> generateTitle({
    required String transcript,
    int maxWords = 6,
  }) async {
    try {
      AppLogger.info('Starting title generation');
      
      final prompt = '''
You are an expert at creating compelling, memorable product titles.

Create a $maxWords-word title for the following product idea that is:
1. Clear and descriptive
2. Memorable and engaging
3. Professional yet approachable

Transcript:
\"\"\"
$transcript
\"\"\"

Title (exactly $maxWords words or less):''';

      final response = await _openAIService.generateChatCompletion(
        prompt: prompt,
        model: 'gpt-3.5-turbo',
        temperature: 0.5,
        maxTokens: 50,
      );

      final title = response.trim().replaceAll('"', '');
      
      AppLogger.info('Title generation completed successfully');
      return title;
    } catch (e, stackTrace) {
      AppLogger.error('Title generation failed', e, stackTrace);
      if (e is AppError) rethrow;
      throw AppError.aiProcessing(
        message: 'Failed to generate title',
        details: e.toString(),
      );
    }
  }

  String _buildPRDPrompt({
    required String transcript,
    required String ideaTitle,
    String? existingSummary,
  }) {
    return '''
You are a senior product manager with expertise in creating comprehensive Product Requirements Documents (PRDs).

Create a detailed PRD for the following product idea. Return your response as a valid JSON object with the exact structure shown below.

Product Idea: "$ideaTitle"
${existingSummary != null ? 'Summary: $existingSummary' : ''}

Transcript:
\"\"\"
$transcript
\"\"\"

Return a JSON object with this exact structure:
{
  "title": "Product title",
  "objectives": "Clear objectives paragraph",
  "problemStatement": "Problem being solved paragraph",
  "targetAudience": "Target audience description",
  "keyFeatures": ["Feature 1", "Feature 2", "Feature 3"],
  "userStories": [
    {
      "id": "story-1",
      "title": "Story title",
      "description": "As a [user], I want [goal] so that [benefit]",
      "acceptanceCriteria": ["Criteria 1", "Criteria 2"],
      "priority": "high",
      "estimatedEffort": "medium"
    }
  ],
  "functionalRequirements": [
    {
      "id": "req-1",
      "title": "Requirement title",
      "description": "Detailed requirement description",
      "priority": "high",
      "category": "core"
    }
  ],
  "successMetrics": ["Metric 1", "Metric 2", "Metric 3"],
  "technicalConsiderations": {
    "scalability": "Scalability considerations",
    "security": "Security requirements",
    "performance": "Performance requirements",
    "integration": "Integration needs"
  }
}

Priority values: "critical", "high", "medium", "low"
Effort values: "small", "medium", "large", "extra_large"
Category values: "core", "feature", "integration", "performance", "security"

JSON Response:''';
  }

  String _buildImplementationGuidePrompt({
    required String transcript,
    required PRD prd,
    required String targetPlatform,
    required List<String> preferredTechnologies,
  }) {
    final techPreferences = preferredTechnologies.isNotEmpty 
        ? 'Preferred technologies: ${preferredTechnologies.join(', ')}'
        : '';

    return '''
You are a senior software architect with expertise in creating detailed implementation guides.

Create a comprehensive implementation guide for the following PRD. Return your response as a valid JSON object.

Target Platform: $targetPlatform
$techPreferences

PRD Title: ${prd.title}
Key Features: ${prd.keyFeatures.join(', ')}
Functional Requirements: ${prd.functionalRequirements.length} requirements

Original Transcript:
\"\"\"
$transcript
\"\"\"

Return a JSON object with this exact structure:
{
  "title": "Implementation Guide for [Product]",
  "overview": "High-level implementation overview paragraph",
  "architecture": {
    "pattern": "Architecture pattern (e.g., MVC, MVVM, Microservices)",
    "components": ["Component 1", "Component 2"],
    "dataFlow": "Data flow description",
    "scalabilityConsiderations": "Scalability approach"
  },
  "recommendedFrameworks": ["Framework 1", "Framework 2"],
  "recommendedLibraries": ["Library 1", "Library 2"],
  "roadmap": {
    "phases": [
      {
        "name": "Phase 1",
        "description": "Phase description",
        "duration": "2-3 weeks",
        "deliverables": ["Deliverable 1", "Deliverable 2"]
      }
    ],
    "totalEstimatedDuration": "8-12 weeks",
    "progressPercentage": 0.0
  },
  "milestones": [
    {
      "id": "milestone-1",
      "title": "Milestone title",
      "description": "Milestone description",
      "targetDate": "2024-02-15",
      "deliverables": ["Deliverable 1"],
      "isCompleted": false,
      "priority": "high"
    }
  ],
  "bestPractices": {
    "codeQuality": "Code quality guidelines",
    "testing": "Testing approach",
    "documentation": "Documentation standards",
    "security": "Security best practices"
  },
  "testingStrategy": ["Unit testing", "Integration testing", "E2E testing"],
  "deploymentConsiderations": {
    "environment": "Deployment environment setup",
    "cicd": "CI/CD pipeline recommendations",
    "monitoring": "Monitoring and logging approach",
    "scaling": "Scaling strategy"
  }
}

JSON Response:''';
  }

  PRD _parsePRDResponse(String response) {
    try {
      // Clean the response to extract JSON
      final jsonStart = response.indexOf('{');
      final jsonEnd = response.lastIndexOf('}') + 1;
      
      if (jsonStart == -1 || jsonEnd <= jsonStart) {
        throw AppError.aiProcessing(
          message: 'Invalid PRD response format',
          details: 'Could not find valid JSON in response',
        );
      }

      final jsonString = response.substring(jsonStart, jsonEnd);
      final data = jsonDecode(jsonString) as Map<String, dynamic>;

      // Parse user stories
      final userStoriesData = data['userStories'] as List? ?? [];
      final userStories = userStoriesData.map((story) {
        final description = story['description'] ?? '';
        final parts = _parseUserStoryDescription(description);
        
        return UserStory(
          id: story['id'] ?? _uuid.v4(),
          role: parts['role'] ?? 'user',
          feature: parts['feature'] ?? story['title'] ?? '',
          benefit: parts['benefit'] ?? 'achieve their goal',
          acceptanceCriteria: List<String>.from(story['acceptanceCriteria'] ?? []),
          priority: _parsePriority(story['priority']),
        );
      }).toList();

      // Parse functional requirements
      final requirementsData = data['functionalRequirements'] as List? ?? [];
      final requirements = requirementsData.map((req) {
        return FunctionalRequirement(
          id: req['id'] ?? _uuid.v4(),
          title: req['title'] ?? '',
          description: req['description'] ?? '',
          acceptanceCriteria: List<String>.from(req['acceptanceCriteria'] ?? []),
          type: _parseRequirementType(req['category']),
          priority: _parsePriority(req['priority']),
          dependencies: List<String>.from(req['dependencies'] ?? []),
        );
      }).toList();

      return PRD(
        id: _uuid.v4(),
        title: data['title'] ?? 'Untitled PRD',
        objectives: data['objectives'] ?? '',
        problemStatement: data['problemStatement'] ?? '',
        targetAudience: data['targetAudience'] ?? '',
        keyFeatures: List<String>.from(data['keyFeatures'] ?? []),
        userStories: userStories,
        functionalRequirements: requirements,
        successMetrics: List<String>.from(data['successMetrics'] ?? []),
        technicalConsiderations: Map<String, dynamic>.from(data['technicalConsiderations'] ?? {}),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    } catch (e) {
      AppLogger.error('Failed to parse PRD response', e);
      throw AppError.aiProcessing(
        message: 'Failed to parse PRD response',
        details: e.toString(),
      );
    }
  }

  ImplementationGuide _parseImplementationGuideResponse(String response) {
    try {
      // Clean the response to extract JSON
      final jsonStart = response.indexOf('{');
      final jsonEnd = response.lastIndexOf('}') + 1;
      
      if (jsonStart == -1 || jsonEnd <= jsonStart) {
        throw AppError.aiProcessing(
          message: 'Invalid implementation guide response format',
          details: 'Could not find valid JSON in response',
        );
      }

      final jsonString = response.substring(jsonStart, jsonEnd);
      final data = jsonDecode(jsonString) as Map<String, dynamic>;

      // Parse architecture
      final archData = data['architecture'] as Map<String, dynamic>? ?? {};
      final architecture = TechnicalArchitecture(
        id: _uuid.v4(),
        overview: archData['dataFlow'] ?? 'Technical architecture overview',
        components: List<String>.from(archData['components'] ?? []),
        technologies: {
          'pattern': archData['pattern'] ?? 'MVC',
        },
        patterns: [archData['pattern'] ?? 'MVC'],
        infrastructure: {
          'scalability': archData['scalabilityConsiderations'] ?? '',
        },
        securityConsiderations: [],
        scalabilityConsiderations: [archData['scalabilityConsiderations'] ?? ''],
      );

      // Parse roadmap
      final roadmapData = data['roadmap'] as Map<String, dynamic>? ?? {};
      final totalDurationText = roadmapData['totalEstimatedDuration'] ?? '8-12 weeks';
      final totalDuration = _parseDurationFromText(totalDurationText);

      final roadmap = DevelopmentRoadmap(
        id: _uuid.v4(),
        title: 'Implementation Roadmap',
        description: 'Development roadmap for ${data['title'] ?? 'the project'}',
        milestones: [], // Will be populated separately
        totalEstimatedDuration: totalDuration,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(totalDuration),
        assumptions: {
          'team_size': 'Small development team (2-4 developers)',
          'complexity': 'Medium complexity project',
        },
        risks: [
          'Technical complexity may increase timeline',
          'Third-party integrations may cause delays',
        ],
      );

      // Parse milestones
      final milestonesData = data['milestones'] as List? ?? [];
      final milestones = milestonesData.map((milestone) {
        final estimatedDuration = _parseDurationFromText(milestone['duration'] ?? '2 weeks');
        
        return Milestone(
          id: milestone['id'] ?? _uuid.v4(),
          title: milestone['title'] ?? '',
          description: milestone['description'] ?? '',
          deliverables: List<String>.from(milestone['deliverables'] ?? []),
          estimatedDuration: estimatedDuration,
          dependencies: List<String>.from(milestone['dependencies'] ?? []),
          status: MilestoneStatus.notStarted,
          startDate: null,
          endDate: null,
        );
      }).toList();

      return ImplementationGuide(
        id: _uuid.v4(),
        title: data['title'] ?? 'Implementation Guide',
        overview: data['overview'] ?? '',
        architecture: architecture,
        recommendedFrameworks: List<String>.from(data['recommendedFrameworks'] ?? []),
        recommendedLibraries: List<String>.from(data['recommendedLibraries'] ?? []),
        roadmap: roadmap,
        milestones: milestones,
        bestPractices: Map<String, dynamic>.from(data['bestPractices'] ?? {}),
        testingStrategy: List<String>.from(data['testingStrategy'] ?? []),
        deploymentConsiderations: Map<String, dynamic>.from(data['deploymentConsiderations'] ?? {}),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    } catch (e) {
      AppLogger.error('Failed to parse implementation guide response', e);
      throw AppError.aiProcessing(
        message: 'Failed to parse implementation guide response',
        details: e.toString(),
      );
    }
  }

  Priority _parsePriority(String? priority) {
    switch (priority?.toLowerCase()) {
      case 'critical':
        return Priority.critical;
      case 'high':
        return Priority.high;
      case 'medium':
        return Priority.medium;
      case 'low':
        return Priority.low;
      default:
        return Priority.medium;
    }
  }



  RequirementType _parseRequirementType(String? category) {
    switch (category?.toLowerCase()) {
      case 'core':
      case 'feature':
        return RequirementType.functional;
      case 'integration':
      case 'technical':
        return RequirementType.technical;
      case 'performance':
      case 'security':
        return RequirementType.nonFunctional;
      case 'business':
        return RequirementType.business;
      default:
        return RequirementType.functional;
    }
  }

  Map<String, String> _parseUserStoryDescription(String description) {
    // Parse "As a [role], I want [feature] so that [benefit]" format
    final regex = RegExp(r'As a (.+?), I want (.+?) so that (.+)', caseSensitive: false);
    final match = regex.firstMatch(description);
    
    if (match != null) {
      return {
        'role': match.group(1)?.trim() ?? 'user',
        'feature': match.group(2)?.trim() ?? '',
        'benefit': match.group(3)?.trim() ?? '',
      };
    }
    
    // Fallback parsing
    return {
      'role': 'user',
      'feature': description,
      'benefit': 'achieve their goal',
    };
  }

  Duration _parseDurationFromText(String durationText) {
    // Parse duration text like "2-3 weeks", "8-12 weeks", "1 month"
    final weekMatch = RegExp(r'(\d+)(?:-(\d+))?\s*weeks?').firstMatch(durationText.toLowerCase());
    if (weekMatch != null) {
      final weeks = int.tryParse(weekMatch.group(2) ?? weekMatch.group(1) ?? '4') ?? 4;
      return Duration(days: weeks * 7);
    }
    
    final monthMatch = RegExp(r'(\d+)(?:-(\d+))?\s*months?').firstMatch(durationText.toLowerCase());
    if (monthMatch != null) {
      final months = int.tryParse(monthMatch.group(2) ?? monthMatch.group(1) ?? '2') ?? 2;
      return Duration(days: months * 30);
    }
    
    final dayMatch = RegExp(r'(\d+)(?:-(\d+))?\s*days?').firstMatch(durationText.toLowerCase());
    if (dayMatch != null) {
      final days = int.tryParse(dayMatch.group(2) ?? dayMatch.group(1) ?? '14') ?? 14;
      return Duration(days: days);
    }
    
    // Default to 4 weeks
    return const Duration(days: 28);
  }
}