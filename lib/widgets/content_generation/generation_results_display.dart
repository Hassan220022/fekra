import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../models/idea.dart';
import '../../widgets/common/expandable_section.dart';
import '../../widgets/idea/prd_display.dart';
import '../../widgets/idea/implementation_guide_display.dart';

class GenerationResultsDisplay extends StatelessWidget {
  final Idea idea;
  final bool isGenerating;
  final VoidCallback? onRegenerateRequested;

  const GenerationResultsDisplay({
    super.key,
    required this.idea,
    required this.isGenerating,
    this.onRegenerateRequested,
  });

  @override
  Widget build(BuildContext context) {
    if (isGenerating) {
      return _buildGeneratingState(context);
    }

    if (!idea.hasPRD && !idea.hasImplementationGuide) {
      return _buildEmptyState(context);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Idea summary
          _buildIdeaSummary(context),
          
          const SizedBox(height: AppConstants.defaultPadding),
          
          // PRD Section
          if (idea.hasPRD) ...[
            ExpandableSection(
              title: 'Product Requirements Document',
              subtitle: '${idea.prd!.keyFeatures.length} key features, ${idea.prd!.functionalRequirements.length} requirements',
              icon: Icons.description,
              isExpanded: true,
              child: PRDDisplay(prd: idea.prd!),
            ),
            
            const SizedBox(height: AppConstants.defaultPadding),
          ],
          
          // Implementation Guide Section
          if (idea.hasImplementationGuide) ...[
            ExpandableSection(
              title: 'Implementation Guide',
              subtitle: '${idea.implementationGuide!.milestones.length} milestones, ${idea.implementationGuide!.recommendedFrameworks.length} frameworks',
              icon: Icons.code,
              isExpanded: true,
              child: ImplementationGuideDisplay(guide: idea.implementationGuide!),
            ),
          ],
          
          // Regenerate option
          if (onRegenerateRequested != null && idea.isComplete) ...[
            const SizedBox(height: AppConstants.defaultPadding),
            
            _buildRegenerateOption(context),
          ],
          
          const SizedBox(height: AppConstants.defaultPadding * 2),
        ],
      ),
    );
  }

  Widget _buildGeneratingState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            'Generating content...',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            'This may take a few minutes',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_awesome,
            size: 64,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            'Ready to Generate',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            'AI will analyze your idea and create a comprehensive PRD and implementation guide.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildIdeaSummary(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: AppConstants.smallPadding),
              Expanded(
                child: Text(
                  idea.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.smallPadding,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(idea.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  idea.statusDisplayName,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _getStatusColor(idea.status),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          
          if (idea.summary.isNotEmpty) ...[
            const SizedBox(height: AppConstants.smallPadding),
            Text(
              idea.summary,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          
          const SizedBox(height: AppConstants.smallPadding),
          
          Row(
            children: [
              Icon(
                Icons.schedule,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                'Created ${_formatDate(idea.createdAt)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              if (idea.wordCount > 0) ...[
                Icon(
                  Icons.text_fields,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  '${idea.wordCount} words',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRegenerateOption(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.refresh,
                color: AppColors.warning,
                size: 20,
              ),
              const SizedBox(width: AppConstants.smallPadding),
              Text(
                'Want to improve the results?',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppConstants.smallPadding),
          
          Text(
            'You can regenerate the PRD and implementation guide with different options or if you\'re not satisfied with the current results.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          
          const SizedBox(height: AppConstants.defaultPadding),
          
          const SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onRegenerateRequested,
              icon: const Icon(Icons.refresh),
              label: const Text('Regenerate Content'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.warning,
                side: BorderSide(color: AppColors.warning),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(IdeaStatus status) {
    switch (status) {
      case IdeaStatus.completed:
        return AppColors.success;
      case IdeaStatus.generating:
      case IdeaStatus.analyzing:
      case IdeaStatus.transcribing:
        return AppColors.primary;
      case IdeaStatus.error:
        return AppColors.error;
      case IdeaStatus.draft:
        return AppColors.warning;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }
}