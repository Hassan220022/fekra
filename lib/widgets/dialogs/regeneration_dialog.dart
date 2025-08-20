import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/content_regeneration_service.dart';
import '../../models/idea.dart';

/// Dialog for content regeneration with progress tracking
class RegenerationDialog extends StatefulWidget {
  final Idea originalIdea;
  final String updatedTranscript;
  final bool regeneratePRD;
  final bool regenerateGuide;
  final VoidCallback? onCancel;
  final Function(RegenerationResult)? onComplete;

  const RegenerationDialog({
    super.key,
    required this.originalIdea,
    required this.updatedTranscript,
    this.regeneratePRD = true,
    this.regenerateGuide = true,
    this.onCancel,
    this.onComplete,
  });

  @override
  State<RegenerationDialog> createState() => _RegenerationDialogState();
}

class _RegenerationDialogState extends State<RegenerationDialog>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _pulseController;
  late Animation<double> _progressAnimation;
  late Animation<double> _pulseAnimation;

  RegenerationProgress _currentProgress = RegenerationProgress.analyzing;
  bool _isCompleted = false;
  bool _hasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _pulseController.repeat(reverse: true);
    _startRegeneration();
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _startRegeneration() async {
    try {
      // Simulate progress updates
      await _updateProgress(RegenerationProgress.analyzing);
      await Future.delayed(const Duration(seconds: 1));

      if (widget.regeneratePRD) {
        await _updateProgress(RegenerationProgress.generatingPRD);
        await Future.delayed(const Duration(seconds: 2));
      }

      if (widget.regenerateGuide) {
        await _updateProgress(RegenerationProgress.generatingGuide);
        await Future.delayed(const Duration(seconds: 2));
      }

      await _updateProgress(RegenerationProgress.completing);
      await Future.delayed(const Duration(milliseconds: 500));

      // Perform actual regeneration
      final result = await ContentRegenerationService.instance.regenerateContent(
        originalIdea: widget.originalIdea,
        updatedTranscript: widget.updatedTranscript,
        regeneratePRD: widget.regeneratePRD,
        regenerateGuide: widget.regenerateGuide,
      );

      if (result.success) {
        await _updateProgress(RegenerationProgress.completed);
        setState(() {
          _isCompleted = true;
        });
        
        await Future.delayed(const Duration(seconds: 1));
        widget.onComplete?.call(result);
        if (mounted) Navigator.of(context).pop(result);
      } else {
        setState(() {
          _hasError = true;
          _errorMessage = result.error ?? 'Unknown error occurred';
        });
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _updateProgress(RegenerationProgress progress) async {
    setState(() {
      _currentProgress = progress;
    });
    
    _progressController.animateTo(progress.progress);
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildProgressSection(),
            const SizedBox(height: 24),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _hasError ? 1.0 : _pulseAnimation.value,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: _hasError
                        ? [AppColors.error, AppColors.error.withValues(alpha: 0.8)]
                        : _isCompleted
                            ? [AppColors.success, AppColors.success.withValues(alpha: 0.8)]
                            : [AppColors.primary, AppColors.primaryDark],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _hasError
                      ? Icons.error_rounded
                      : _isCompleted
                          ? Icons.check_rounded
                          : Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Text(
          _hasError
              ? 'Regeneration Failed'
              : _isCompleted
                  ? 'Regeneration Complete!'
                  : 'Regenerating Content',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: _hasError ? AppColors.error : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _hasError
              ? _errorMessage ?? 'An error occurred during regeneration'
              : _isCompleted
                  ? 'Your content has been successfully updated'
                  : 'Please wait while we regenerate your content...',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildProgressSection() {
    if (_hasError || _isCompleted) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        // Progress bar
        Container(
          width: double.infinity,
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(4),
          ),
          child: AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              return Fractionallyconst SizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _progressAnimation.value,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        // Progress text
        Text(
          _currentProgress.message ?? 'Processing...',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${(_currentProgress.progress * 100).toInt()}% complete',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    if (_hasError) {
      return Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: () {
                widget.onCancel?.call();
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _hasError = false;
                  _errorMessage = null;
                  _currentProgress = RegenerationProgress.analyzing;
                });
                _startRegeneration();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ),
        ],
      );
    }

    if (_isCompleted) {
      return const SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.success,
            foregroundColor: Colors.white,
          ),
          child: const Text('Done'),
        ),
      );
    }

    return const SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () {
          widget.onCancel?.call();
          Navigator.of(context).pop();
        },
        child: const Text('Cancel'),
      ),
    );
  }
}
