import 'package:flutter/material.dart';
import '../../models/idea.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../utils/date_utils.dart';

class IdeaListItem extends StatelessWidget {
  final Idea idea;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onShare;

  const IdeaListItem({
    super.key,
    required this.idea,
    this.onTap,
    this.onDelete,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 6,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  children: [
                    // Enhanced category icon with gradient
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            _getCategoryColor().withValues(alpha: 0.15),
                            _getCategoryColor().withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _getCategoryColor().withValues(alpha: 0.1),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        _getCategoryIcon(),
                        size: 22,
                        color: _getCategoryColor(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            idea.title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              fontSize: 17,
                              letterSpacing: -0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppDateUtils.formatRelativeTime(idea.createdAt),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildStatusChip(context),
                    const SizedBox(width: 8),
                    _buildActionsMenu(context),
                  ],
                ),

                const SizedBox(height: 16),

                // Summary with enhanced styling
                if (idea.summary.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.1),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      idea.summary,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.5,
                        fontSize: 15,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Enhanced footer with categories and metrics
                if (idea.categoryIds.isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.folder_outlined,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${idea.categoryIds.length} ${idea.categoryIds.length == 1 ? 'category' : 'categories'}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (idea.transcript.isNotEmpty) ...[
                        Icon(
                          Icons.mic_rounded,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${(idea.transcript.length / 100).ceil()}min read',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color chipColor;
    String statusText;
    IconData? statusIcon;

    switch (idea.status) {
      case IdeaStatus.draft:
        chipColor = AppColors.primary;
        statusText = 'Draft';
        statusIcon = Icons.edit_rounded;
        break;
      case IdeaStatus.transcribing:
        chipColor = AppColors.info;
        statusText = 'Transcribing';
        statusIcon = Icons.mic_rounded;
        break;
      case IdeaStatus.analyzing:
        chipColor = AppColors.warning;
        statusText = 'Analyzing';
        statusIcon = Icons.analytics_rounded;
        break;
      case IdeaStatus.generating:
        chipColor = AppColors.info;
        statusText = 'Generating';
        statusIcon = Icons.auto_awesome_rounded;
        break;
      case IdeaStatus.completed:
        chipColor = AppColors.success;
        statusText = 'Complete';
        statusIcon = Icons.check_circle_rounded;
        break;
      case IdeaStatus.error:
        chipColor = AppColors.error;
        statusText = 'Error';
        statusIcon = Icons.error_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            chipColor.withValues(alpha: 0.15),
            chipColor.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: chipColor.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            statusIcon,
            size: 12,
            color: chipColor,
          ),
          const SizedBox(width: 4),
          Text(
            statusText,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: chipColor,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildActionsMenu(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_vert,
        size: 20,
        color: AppColors.textSecondary,
      ),
      onSelected: (value) {
        switch (value) {
          case 'share':
            onShare?.call();
            break;
          case 'delete':
            onDelete?.call();
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'share',
          child: Row(
            children: [
              Icon(Icons.share_outlined, size: 20),
              const SizedBox(width: AppConstants.smallPadding),
              Text('Share'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, size: 20, color: AppColors.error),
              const SizedBox(width: AppConstants.smallPadding),
              Text('Delete', style: TextStyle(color: AppColors.error)),
            ],
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor() {
    // Return different colors based on idea content or status
    switch (idea.status) {
      case IdeaStatus.completed:
        return AppColors.success;
      case IdeaStatus.transcribing:
      case IdeaStatus.analyzing:
      case IdeaStatus.generating:
        return AppColors.info;
      case IdeaStatus.error:
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }

  IconData _getCategoryIcon() {
    // Return different icons based on idea content
    if (idea.title.toLowerCase().contains('product')) {
      return Icons.inventory_2_rounded;
    } else if (idea.title.toLowerCase().contains('feature')) {
      return Icons.star_rounded;
    } else if (idea.title.toLowerCase().contains('business')) {
      return Icons.business_rounded;
    } else {
      return Icons.lightbulb_rounded;
    }
  }
}