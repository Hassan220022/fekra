import 'package:flutter/material.dart';
import '../../models/implementation_guide.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';

class ImplementationGuideViewer extends StatelessWidget {
  final ImplementationGuide? guide;
  final VoidCallback? onRegeneratePressed;

  const ImplementationGuideViewer({
    super.key,
    this.guide,
    this.onRegeneratePressed,
  });

  @override
  Widget build(BuildContext context) {
    if (guide == null) {
      return _buildEmptyState(context);
    }

    final implementationGuide = guide!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Text(
                'Implementation Guide',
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

          // Technical Architecture
          if (implementationGuide.architecture != null) ...[
            _buildSectionHeader(context, 'Technical Architecture'),
            const SizedBox(height: AppConstants.smallPadding),
            _buildArchitectureSection(context, implementationGuide.architecture!),
            const SizedBox(height: AppConstants.largePadding),
          ],

          // Recommended Frameworks
          if (implementationGuide.recommendedFrameworks.isNotEmpty) ...[
            _buildSectionHeader(context, 'Recommended Frameworks & Libraries'),
            const SizedBox(height: AppConstants.smallPadding),
            ...implementationGuide.recommendedFrameworks.map((framework) =>
              _buildBulletPoint(context, framework)
            ),
            const SizedBox(height: AppConstants.largePadding),
          ],

          // Development Roadmap
          if (implementationGuide.roadmap != null) ...[
            _buildSectionHeader(context, 'Development Roadmap'),
            const SizedBox(height: AppConstants.smallPadding),
            _buildRoadmapSection(context, implementationGuide.roadmap!),
            const SizedBox(height: AppConstants.largePadding),
          ],

          // Milestones
          if (implementationGuide.milestones.isNotEmpty) ...[
            _buildSectionHeader(context, 'Project Milestones'),
            const SizedBox(height: AppConstants.smallPadding),
            ...implementationGuide.milestones.map((milestone) =>
              _buildMilestone(context, milestone)
            ),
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
                Icons.code_outlined,
                size: 40,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: AppConstants.defaultPadding),

            Text(
              'No Implementation Guide',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: AppConstants.smallPadding),

            Text(
              'The implementation guide will appear here once generated.',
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
                label: const Text('Generate Guide'),
              ),
            ],
          ],
        ),
      ),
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

  Widget _buildArchitectureSection(BuildContext context, dynamic architecture) {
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
          Text(
            architecture.toString(),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildRoadmapSection(BuildContext context, dynamic roadmap) {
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
          Text(
            roadmap.toString(),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildMilestone(BuildContext context, dynamic milestone) {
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
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppConstants.smallPadding),
              Expanded(
                child: Text(
                  milestone.toString(),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}