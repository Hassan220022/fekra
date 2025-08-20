import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../models/idea.dart';
import '../../services/idea_processing_service.dart';
import '../../utils/logger.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../widgets/content_generation/generation_progress_indicator.dart';
import '../../widgets/content_generation/generation_options_panel.dart';
import '../../widgets/content_generation/generation_results_display.dart';

class ContentGenerationScreen extends StatefulWidget {
  final Idea idea;
  final bool regenerateMode;

  const ContentGenerationScreen({
    super.key,
    required this.idea,
    this.regenerateMode = false,
  });

  @override
  State<ContentGenerationScreen> createState() => _ContentGenerationScreenState();
}

class _ContentGenerationScreenState extends State<ContentGenerationScreen> {
  final IdeaProcessingService _processingService = IdeaProcessingService.instance;
  
  bool _isGenerating = false;
  String _currentStatus = '';
  String _targetPlatform = 'web';
  List<String> _preferredTechnologies = [];
  Idea? _updatedIdea;

  @override
  void initState() {
    super.initState();
    _updatedIdea = widget.idea;
    
    // Auto-start generation if this is a new idea without PRD
    if (!widget.regenerateMode && !widget.idea.hasPRD) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startGeneration();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.regenerateMode ? 'Regenerate Content' : 'Generate Content',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          if (!_isGenerating && widget.regenerateMode)
            TextButton.icon(
              onPressed: _startGeneration,
              icon: const Icon(Icons.refresh),
              label: const Text('Regenerate'),
            ),
        ],
      ),
      body: SafeArea(
        child: LoadingOverlay(
          isLoading: false, // We handle loading states internally
          child: Column(
            children: [
              // Progress indicator
              if (_isGenerating) ...[
                GenerationProgressIndicator(
                  currentStatus: _currentStatus,
                  idea: _updatedIdea ?? widget.idea,
                ),
                const SizedBox(height: AppConstants.defaultPadding),
              ],
              
              // Options panel (only show if not currently generating)
              if (!_isGenerating && widget.regenerateMode) ...[
                GenerationOptionsPanel(
                  targetPlatform: _targetPlatform,
                  preferredTechnologies: _preferredTechnologies,
                  onTargetPlatformChanged: (platform) {
                    setState(() {
                      _targetPlatform = platform;
                    });
                  },
                  onPreferredTechnologiesChanged: (technologies) {
                    setState(() {
                      _preferredTechnologies = technologies;
                    });
                  },
                ),
                const SizedBox(height: AppConstants.defaultPadding),
              ],
              
              // Results display
              Expanded(
                child: GenerationResultsDisplay(
                  idea: _updatedIdea ?? widget.idea,
                  isGenerating: _isGenerating,
                  onRegenerateRequested: widget.regenerateMode ? null : () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => ContentGenerationScreen(
                          idea: _updatedIdea ?? widget.idea,
                          regenerateMode: true,
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              // Action buttons
              if (!_isGenerating) ...[
                Padding(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Back'),
                        ),
                      ),
                      const SizedBox(width: AppConstants.defaultPadding),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _updatedIdea?.isComplete == true
                              ? () => _navigateToIdeaDetail()
                              : null,
                          child: const Text('View Idea'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startGeneration() async {
    if (_isGenerating) return;

    setState(() {
      _isGenerating = true;
      _currentStatus = 'Preparing generation...';
    });

    try {
      Idea updatedIdea;
      
      if (widget.regenerateMode) {
        // Regenerate both PRD and implementation guide
        updatedIdea = await _processingService.regenerateContentForIdea(
          idea: widget.idea,
          targetPlatform: _targetPlatform,
          preferredTechnologies: _preferredTechnologies,
          onStatusUpdate: (message) {
            if (mounted) {
              setState(() {
                _currentStatus = message;
              });
            }
          },
        );
      } else if (!widget.idea.hasPRD) {
        // Generate PRD first
        updatedIdea = await _processingService.generatePRDForIdea(
          idea: widget.idea,
          onStatusUpdate: (message) {
            if (mounted) {
              setState(() {
                _currentStatus = message;
              });
            }
          },
        );
        
        // Then generate implementation guide
        updatedIdea = await _processingService.generateImplementationGuideForIdea(
          idea: updatedIdea,
          targetPlatform: _targetPlatform,
          preferredTechnologies: _preferredTechnologies,
          onStatusUpdate: (message) {
            if (mounted) {
              setState(() {
                _currentStatus = message;
              });
            }
          },
        );
      } else {
        // Just generate implementation guide
        updatedIdea = await _processingService.generateImplementationGuideForIdea(
          idea: widget.idea,
          targetPlatform: _targetPlatform,
          preferredTechnologies: _preferredTechnologies,
          onStatusUpdate: (message) {
            if (mounted) {
              setState(() {
                _currentStatus = message;
              });
            }
          },
        );
      }

      // Update the idea
      if (mounted) {
        
        setState(() {
          _updatedIdea = updatedIdea;
          _isGenerating = false;
          _currentStatus = 'Generation completed successfully!';
        });
      }

    } catch (e, stackTrace) {
      AppLogger.error('Content generation failed', e, stackTrace);
      
      if (mounted) {
        setState(() {
          _isGenerating = false;
          _currentStatus = 'Generation failed: ${e.toString()}';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Generation failed: ${e.toString()}'),
            backgroundColor: AppColors.error,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _startGeneration,
            ),
          ),
        );
      }
    }
  }

  void _navigateToIdeaDetail() {
    if (_updatedIdea != null) {
      Navigator.of(context).pushReplacementNamed(
        '/idea-detail',
        arguments: _updatedIdea,
      );
    }
  }
}