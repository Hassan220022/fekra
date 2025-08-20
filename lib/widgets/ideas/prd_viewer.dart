import 'package:flutter/material.dart';
import '../../models/prd.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';

class PRDViewer extends StatelessWidget {
  final PRD? prd;
  final VoidCallback? onRegeneratePressed;

  const PRDViewer({
    super.key,
    this.prd,
    this.onRegeneratePressed,
  });

  @override
  Widget build(BuildContext context) {
    if (prd == null) {
      return _buildEmptyState(context);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Text(
                'Product Requirements Document',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (onRegeneratePressed != null)
                OutlinedButton.icon(
                  onPressed: onRegeneratePressed,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Regenerate'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.defaultPadding,
                      vertical: AppConstants.smallPadding,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: AppConstants.largePadding),

          // Title
          _buildSection(
            context,
            'Project Title',
            prd!.title,
          ),

          // Objectives
          _buildSection(
            context,
            'Objectives',
            prd!.objectives,
          ),

          // Key Features
          if (prd!.keyFeatures.isNotEmpty) ...[
            _buildSectionHeader(context, 'Key Features'),
            const SizedBox(height: AppConstants.smallPadding),
            ...prd!.keyFeatures.map((feature) => _buildBulletPoint(context, feature)),
            const SizedBox(height: AppConstants.largePadding),
          ],

          // User Stories
          if (prd!.userStories.isNotEmpty) ...[
            _buildSectionHeader(context, 'User Stories'),
            const SizedBox(height: AppConstants.smallPadding),
            ...prd!.userStories.map((story) => _buildUserStory(context, story)),
            const SizedBox(height: AppConstants.largePadding),
          ],

          // Functional Requirements
          if (prd!.functionalRequirements.isNotEmpty) ...[
            _buildSectionHeader(context, 'Functional Requirements'),
            const SizedBox(height: AppConstants.smallPadding),
            ...prd!.functionalRequirements.map((req) => _buildFunctionalRequirement(context, req)),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.largePadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.textSecondary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.description_outlined,
                size: 40,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: AppConstants.defaultPadding),

            Text(
              'No PRD Generated',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: AppConstants.smallPadding),

            Text(
              'The Product Requirements Document will appear here once generated.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),

            if (onRegeneratePressed != null) ...[
              const SizedBox(height: AppConstants.largePadding),
              ElevatedButton.icon(
                onPressed: onRegeneratePressed,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Generate PRD'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, title),
        const SizedBox(height: AppConstants.smallPadding),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            content,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: AppConstants.largePadding),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildBulletPoint(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.smallPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppConstants.smallPadding),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserStory(BuildContext context, dynamic story) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (story.title != null) ...[
            Text(
              story.title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
          ],
          Text(
            story.description ?? story.toString(),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildFunctionalRequirement(BuildContext context, dynamic requirement) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (requirement.title != null) ...[
            Text(
              requirement.title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
          ],
          Text(
            requirement.description ?? requirement.toString(),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}