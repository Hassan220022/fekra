import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../models/implementation_guide.dart';
import '../../models/shared_enums.dart';
import '../../widgets/common/expandable_section.dart';

class ImplementationGuideDisplay extends StatelessWidget {
  final ImplementationGuide guide;

  const ImplementationGuideDisplay({
    super.key,
    required this.guide,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Overview
        _buildSection(
          context,
          title: 'Overview',
          icon: Icons.visibility,
          content: Text(
            guide.overview,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Technical Architecture
        ExpandableSection(
          title: 'Technical Architecture',
          subtitle: '${guide.architecture.components.length} components',
          icon: Icons.architecture,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Architecture overview
              Container(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppConstants.borderRadius / 2),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Architecture Overview',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppConstants.smallPadding),
                    Text(
                      guide.architecture.overview,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: AppConstants.defaultPadding),
              
              // Components
              if (guide.architecture.components.isNotEmpty) ...[
                Text(
                  'Components',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppConstants.smallPadding),
                
                Wrap(
                  spacing: AppConstants.smallPadding,
                  runSpacing: AppConstants.smallPadding,
                  children: guide.architecture.components.map((component) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.smallPadding,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        component,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                
                const SizedBox(height: AppConstants.defaultPadding),
              ],
              
              // Technologies
              if (guide.architecture.technologies.isNotEmpty) ...[
                Text(
                  'Technologies',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppConstants.smallPadding),
                
                ...guide.architecture.technologies.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(
                          width: 80,
                          child: Text(
                            '${entry.key}:',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
        
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Recommended Technologies
        Row(
          children: [
            // Frameworks
            if (guide.recommendedFrameworks.isNotEmpty) ...[
              Expanded(
                child: _buildTechnologySection(
                  context,
                  title: 'Frameworks',
                  technologies: guide.recommendedFrameworks,
                  color: AppColors.secondary,
                ),
              ),
            ],
            
            if (guide.recommendedFrameworks.isNotEmpty && guide.recommendedLibraries.isNotEmpty)
              const SizedBox(width: AppConstants.defaultPadding),
            
            // Libraries
            if (guide.recommendedLibraries.isNotEmpty) ...[
              Expanded(
                child: _buildTechnologySection(
                  context,
                  title: 'Libraries',
                  technologies: guide.recommendedLibraries,
                  color: AppColors.accent,
                ),
              ),
            ],
          ],
        ),
        
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Development Roadmap
        ExpandableSection(
          title: 'Development Roadmap',
          subtitle: '${guide.roadmap.totalEstimatedDurationText} • ${guide.roadmap.progressPercentage.toInt()}% complete',
          icon: Icons.timeline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Roadmap overview
              Container(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppConstants.borderRadius / 2),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Total Duration: ${guide.roadmap.totalEstimatedDurationText}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: AppConstants.smallPadding),
                    
                    // Progress bar
                    LinearProgressIndicator(
                      value: guide.roadmap.progressPercentage / 100,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.success),
                    ),
                    
                    const SizedBox(height: 4),
                    
                    Text(
                      '${guide.roadmap.progressPercentage.toInt()}% Complete',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Milestones
        if (guide.milestones.isNotEmpty) ...[
          ExpandableSection(
            title: 'Milestones',
            subtitle: '${guide.milestones.length} milestones',
            icon: Icons.flag,
            child: Column(
              children: guide.milestones.map((milestone) {
                return Container(
                  margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppConstants.borderRadius / 2),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _getMilestoneIcon(milestone.status),
                            size: 16,
                            color: _getMilestoneColor(milestone.status),
                          ),
                          const SizedBox(width: AppConstants.smallPadding),
                          Expanded(
                            child: Text(
                              milestone.title,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            milestone.estimatedDurationText,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppConstants.smallPadding),
                      
                      Text(
                        milestone.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      
                      if (milestone.deliverables.isNotEmpty) ...[
                        const SizedBox(height: AppConstants.smallPadding),
                        
                        Text(
                          'Deliverables:',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        
                        const SizedBox(height: 4),
                        
                        ...milestone.deliverables.map((deliverable) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '• ',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    deliverable,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          
          const SizedBox(height: AppConstants.defaultPadding),
        ],
        
        // Best Practices
        if (guide.bestPractices.isNotEmpty) ...[
          ExpandableSection(
            title: 'Best Practices',
            subtitle: '${guide.bestPractices.keys.length} areas',
            icon: Icons.star,
            child: Column(
              children: guide.bestPractices.entries.map((entry) {
                return Container(
                  margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppConstants.borderRadius / 2),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.key.toUpperCase(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      
                      const SizedBox(height: AppConstants.smallPadding),
                      
                      Text(
                        entry.value.toString(),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          
          const SizedBox(height: AppConstants.defaultPadding),
        ],
        
        // Testing Strategy
        if (guide.testingStrategy.isNotEmpty) ...[
          _buildSection(
            context,
            title: 'Testing Strategy',
            icon: Icons.bug_report,
            content: Wrap(
              spacing: AppConstants.smallPadding,
              runSpacing: AppConstants.smallPadding,
              children: guide.testingStrategy.map((strategy) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.smallPadding,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    strategy,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppConstants.smallPadding),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: AppConstants.smallPadding),
        
        content,
      ],
    );
  }

  Widget _buildTechnologySection(
    BuildContext context, {
    required String title,
    required List<String> technologies,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        
        const SizedBox(height: AppConstants.smallPadding),
        
        Wrap(
          spacing: AppConstants.smallPadding,
          runSpacing: AppConstants.smallPadding,
          children: technologies.map((tech) {
            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.smallPadding,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Text(
                tech,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  IconData _getMilestoneIcon(MilestoneStatus status) {
    switch (status) {
      case MilestoneStatus.completed:
        return Icons.check_circle;
      case MilestoneStatus.inProgress:
        return Icons.play_circle;
      case MilestoneStatus.blocked:
        return Icons.block;
      case MilestoneStatus.cancelled:
        return Icons.cancel;
      case MilestoneStatus.notStarted:
        return Icons.radio_button_unchecked;
    }
  }

  Color _getMilestoneColor(MilestoneStatus status) {
    switch (status) {
      case MilestoneStatus.completed:
        return AppColors.success;
      case MilestoneStatus.inProgress:
        return AppColors.primary;
      case MilestoneStatus.blocked:
        return AppColors.error;
      case MilestoneStatus.cancelled:
        return AppColors.textSecondary;
      case MilestoneStatus.notStarted:
        return AppColors.textSecondary;
    }
  }
}