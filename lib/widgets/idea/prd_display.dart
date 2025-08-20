import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../models/prd.dart';
import '../../models/shared_enums.dart';
import '../../widgets/common/expandable_section.dart';

class PRDDisplay extends StatelessWidget {
  final PRD prd;

  const PRDDisplay({
    super.key,
    required this.prd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Objectives
        _buildSection(
          context,
          title: 'Objectives',
          icon: Icons.flag,
          content: Text(
            prd.objectives,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Problem Statement
        _buildSection(
          context,
          title: 'Problem Statement',
          icon: Icons.help_outline,
          content: Text(
            prd.problemStatement,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Target Audience
        _buildSection(
          context,
          title: 'Target Audience',
          icon: Icons.people,
          content: Text(
            prd.targetAudience,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Key Features
        _buildSection(
          context,
          title: 'Key Features',
          icon: Icons.star,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: prd.keyFeatures.map((feature) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.smallPadding),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(top: 8, right: AppConstants.smallPadding),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        feature,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        
        const SizedBox(height: AppConstants.defaultPadding),
        
        // User Stories
        if (prd.userStories.isNotEmpty) ...[
          ExpandableSection(
            title: 'User Stories',
            subtitle: '${prd.userStories.length} stories',
            icon: Icons.person,
            child: Column(
              children: prd.userStories.map((story) {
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
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppConstants.smallPadding,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getPriorityColor(story.priority).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              story.priority.name.toUpperCase(),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: _getPriorityColor(story.priority),
                                fontWeight: FontWeight.w600,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppConstants.smallPadding),
                      
                      Text(
                        story.formattedStory,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      
                      if (story.acceptanceCriteria.isNotEmpty) ...[
                        const SizedBox(height: AppConstants.smallPadding),
                        
                        Text(
                          'Acceptance Criteria:',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        
                        const SizedBox(height: 4),
                        
                        ...story.acceptanceCriteria.map((criteria) {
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
                                    criteria,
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
        
        // Functional Requirements
        if (prd.functionalRequirements.isNotEmpty) ...[
          ExpandableSection(
            title: 'Functional Requirements',
            subtitle: '${prd.functionalRequirements.length} requirements',
            icon: Icons.checklist,
            child: Column(
              children: prd.functionalRequirements.map((requirement) {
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
                          Expanded(
                            child: Text(
                              requirement.title,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
                              color: _getPriorityColor(requirement.priority).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              requirement.priority.name.toUpperCase(),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: _getPriorityColor(requirement.priority),
                                fontWeight: FontWeight.w600,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppConstants.smallPadding),
                      
                      Text(
                        requirement.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      
                      if (requirement.acceptanceCriteria.isNotEmpty) ...[
                        const SizedBox(height: AppConstants.smallPadding),
                        
                        Text(
                          'Acceptance Criteria:',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        
                        const SizedBox(height: 4),
                        
                        ...requirement.acceptanceCriteria.map((criteria) {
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
                                    criteria,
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
        
        // Success Metrics
        if (prd.successMetrics.isNotEmpty) ...[
          _buildSection(
            context,
            title: 'Success Metrics',
            icon: Icons.analytics,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: prd.successMetrics.map((metric) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppConstants.smallPadding),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(top: 8, right: AppConstants.smallPadding),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          metric,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          
          const SizedBox(height: AppConstants.defaultPadding),
        ],
        
        // Technical Considerations
        if (prd.technicalConsiderations.isNotEmpty) ...[
          ExpandableSection(
            title: 'Technical Considerations',
            subtitle: '${prd.technicalConsiderations.keys.length} areas',
            icon: Icons.engineering,
            child: Column(
              children: prd.technicalConsiderations.entries.map((entry) {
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

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.critical:
        return AppColors.error;
      case Priority.high:
        return AppColors.warning;
      case Priority.medium:
        return AppColors.primary;
      case Priority.low:
        return AppColors.textSecondary;
    }
  }
}