import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../models/idea.dart';

class GenerationProgressIndicator extends StatefulWidget {
  final String currentStatus;
  final Idea idea;

  const GenerationProgressIndicator({
    super.key,
    required this.currentStatus,
    required this.idea,
  });

  @override
  State<GenerationProgressIndicator> createState() => _GenerationProgressIndicatorState();
}

class _GenerationProgressIndicatorState extends State<GenerationProgressIndicator>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _animationController.repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _getProgressFromStatus(widget.currentStatus);
    
    return Container(
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          // Progress bar
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progress == 1.0 ? AppColors.success : AppColors.primary,
                  ),
                  minHeight: 6,
                ),
              ),
              const SizedBox(width: AppConstants.smallPadding),
              Text(
                '${(progress * 100).toInt()}%',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppConstants.defaultPadding),
          
          // Status message with animated icon
          Row(
            children: [
              AnimatedBuilder(
                animation: _progressAnimation,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _progressAnimation.value * 2 * 3.14159,
                    child: Icon(
                      progress == 1.0 ? Icons.check_circle : Icons.autorenew,
                      color: progress == 1.0 ? AppColors.success : AppColors.primary,
                      size: 20,
                    ),
                  );
                },
              ),
              const SizedBox(width: AppConstants.smallPadding),
              Expanded(
                child: Text(
                  widget.currentStatus,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppConstants.smallPadding),
          
          // Progress steps
          _buildProgressSteps(progress),
        ],
      ),
    );
  }

  Widget _buildProgressSteps(double progress) {
    final steps = [
      _ProgressStep(
        title: 'Analyzing Transcript',
        isCompleted: progress > 0.2,
        isActive: progress <= 0.2 && progress > 0,
      ),
      _ProgressStep(
        title: 'Generating PRD',
        isCompleted: progress > 0.6,
        isActive: progress <= 0.6 && progress > 0.2,
      ),
      _ProgressStep(
        title: 'Creating Implementation Guide',
        isCompleted: progress > 0.9,
        isActive: progress <= 0.9 && progress > 0.6,
      ),
      _ProgressStep(
        title: 'Finalizing',
        isCompleted: progress >= 1.0,
        isActive: progress <= 1.0 && progress > 0.9,
      ),
    ];

    return Row(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: _buildStepIndicator(step),
              ),
              if (index < steps.length - 1)
                Container(
                  width: 20,
                  height: 2,
                  color: step.isCompleted ? AppColors.success : AppColors.border,
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStepIndicator(_ProgressStep step) {
    Color color;
    IconData icon;
    
    if (step.isCompleted) {
      color = AppColors.success;
      icon = Icons.check_circle;
    } else if (step.isActive) {
      color = AppColors.primary;
      icon = Icons.radio_button_checked;
    } else {
      color = AppColors.border;
      icon = Icons.radio_button_unchecked;
    }

    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 16,
        ),
        const SizedBox(height: 4),
        Text(
          step.title,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: step.isActive ? AppColors.textPrimary : AppColors.textSecondary,
            fontSize: 10,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  double _getProgressFromStatus(String status) {
    final statusLower = status.toLowerCase();
    
    if (statusLower.contains('analyzing') || statusLower.contains('preparing')) {
      return 0.1;
    } else if (statusLower.contains('generating product') || statusLower.contains('generating prd')) {
      return 0.4;
    } else if (statusLower.contains('generating implementation')) {
      return 0.7;
    } else if (statusLower.contains('completed') || statusLower.contains('success')) {
      return 1.0;
    } else if (statusLower.contains('failed') || statusLower.contains('error')) {
      return 0.0;
    }
    
    return 0.5; // Default progress
  }
}

class _ProgressStep {
  final String title;
  final bool isCompleted;
  final bool isActive;

  const _ProgressStep({
    required this.title,
    required this.isCompleted,
    required this.isActive,
  });
}