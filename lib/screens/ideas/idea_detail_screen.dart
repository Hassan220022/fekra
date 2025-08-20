import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/idea.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../services/content_regeneration_service.dart';
import '../../widgets/ideas/transcript_editor.dart';
import '../../widgets/ideas/prd_viewer.dart';
import '../../widgets/ideas/implementation_guide_viewer.dart';
import '../../widgets/dialogs/regeneration_dialog.dart';
import '../../utils/logger.dart';
import '../../utils/date_utils.dart';

class IdeaDetailScreen extends StatefulWidget {
  final Idea idea;

  const IdeaDetailScreen({
    super.key,
    required this.idea,
  });

  @override
  State<IdeaDetailScreen> createState() => _IdeaDetailScreenState();
}

class _IdeaDetailScreenState extends State<IdeaDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Idea _currentIdea;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _currentIdea = widget.idea;
    _tabController = TabController(length: 3, vsync: this);
    AppLogger.info('IdeaDetailScreen initialized for idea: ${_currentIdea.id}');
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: _buildAppBar(),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              const Color(0xFFF8F9FA),
            ],
            stops: const [0.0, 0.3],
          ),
        ),
        child: Column(
          children: [
            _buildHeader(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                physics: const BouncingScrollPhysics(),
                children: [
                  TranscriptEditor(
                    idea: _currentIdea,
                    isEditing: _isEditing,
                    onTranscriptChanged: _onTranscriptChanged,
                    onRegeneratePressed: _onRegeneratePressed,
                  ),
                  PRDViewer(
                    prd: _currentIdea.prd,
                    onRegeneratePressed: _onRegeneratePressed,
                  ),
                  ImplementationGuideViewer(
                    guide: _currentIdea.implementationGuide,
                    onRegeneratePressed: _onRegeneratePressed,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        onPressed: () => Navigator.of(context).pop(_currentIdea),
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
          ),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _currentIdea.title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              letterSpacing: -0.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            'Created ${AppDateUtils.formatRelativeTime(_currentIdea.createdAt)}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            onPressed: _shareIdea,
            icon: Icon(
              Icons.share_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            icon: const Icon(Icons.more_vert_rounded, size: 20),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(_isEditing ? Icons.save_rounded : Icons.edit_rounded),
                    const SizedBox(width: 12),
                    Text(_isEditing ? 'Save Changes' : 'Edit Transcript'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'duplicate',
                child: Row(
                  children: [
                    Icon(Icons.copy_rounded),
                    const SizedBox(width: 12),
                    Text('Duplicate Idea'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded, color: AppColors.error),
                    const SizedBox(width: 12),
                    Text('Delete Idea', style: TextStyle(color: AppColors.error)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            _currentIdea.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: AppConstants.smallPadding),

          // Metadata row
          Row(
            children: [
              // Status chip
              _buildStatusChip(),

              const SizedBox(width: AppConstants.defaultPadding),

              // Date
              Text(
                'Created ${AppDateUtils.formatRelativeTime(_currentIdea.createdAt)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),

              const Spacer(),

              // Categories count
              if (_currentIdea.categoryIds.isNotEmpty)
                Row(
                  children: [
                    Icon(
                      Icons.category_outlined,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_currentIdea.categoryIds.length}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip() {
    Color chipColor;
    String statusText;

    switch (_currentIdea.status) {
      case IdeaStatus.draft:
        chipColor = AppColors.warning;
        statusText = 'Draft';
        break;
      case IdeaStatus.transcribing:
        chipColor = AppColors.info;
        statusText = 'Transcribing';
        break;
      case IdeaStatus.analyzing:
        chipColor = AppColors.info;
        statusText = 'Analyzing';
        break;
      case IdeaStatus.generating:
        chipColor = AppColors.info;
        statusText = 'Generating';
        break;
      case IdeaStatus.completed:
        chipColor = AppColors.success;
        statusText = 'Complete';
        break;
      case IdeaStatus.error:
        chipColor = AppColors.error;
        statusText = 'Error';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.smallPadding,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadius / 2),
        border: Border.all(
          color: chipColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        statusText,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: chipColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecondary,
        indicator: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.primaryDark,
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorPadding: const EdgeInsets.all(4),
        dividerColor: Colors.transparent,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
        tabs: const [
          Tab(
            icon: Icon(Icons.text_snippet_rounded, size: 20),
            text: 'Transcript',
            height: 60,
          ),
          Tab(
            icon: Icon(Icons.description_rounded, size: 20),
            text: 'PRD',
            height: 60,
          ),
          Tab(
            icon: Icon(Icons.integration_instructions_rounded, size: 20),
            text: 'Guide',
            height: 60,
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'edit':
        _toggleEdit();
        break;
      case 'duplicate':
        _duplicateIdea();
        break;
      case 'delete':
        _deleteIdea();
        break;
    }
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });

    if (!_isEditing) {
      // Save changes
      _saveChanges();
    }
  }

  void _onTranscriptChanged(String newTranscript) {
    setState(() {
      _currentIdea = _currentIdea.copyWith(transcript: newTranscript);
    });
  }

  void _onRegeneratePressed() async {
    AppLogger.info('Regenerate button pressed');

    // Check if transcript has meaningful changes
    if (!ContentRegenerationService.instance.shouldRegenerate(
      widget.idea.transcript,
      _currentIdea.transcript,
    )) {
      _showNoChangesDialog();
      return;
    }

    // Show regeneration options dialog
    final shouldRegenerate = await _showRegenerationOptionsDialog();
    if (!shouldRegenerate) return;

    // Show regeneration progress dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => RegenerationDialog(
          originalIdea: widget.idea,
          updatedTranscript: _currentIdea.transcript,
          regeneratePRD: true,
          regenerateGuide: true,
          onComplete: (result) {
            if (result.success && result.updatedIdea != null) {
              setState(() {
                _currentIdea = result.updatedIdea!;
              });
              _showSuccessMessage();
            }
          },
        ),
      );
    }
  }

  void _showNoChangesDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No Changes Detected'),
        content: const Text(
          'The transcript hasn\'t changed significantly. '
          'Make some edits to the transcript before regenerating content.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<bool> _showRegenerationOptionsDialog() async {
    if (!mounted) return false;
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Regenerate Content'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This will regenerate the PRD and Implementation Guide based on your updated transcript.',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_rounded,
                    color: AppColors.warning,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Original versions will be replaced. This action cannot be undone.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Regenerate'),
          ),
        ],
      ),
    ) ?? false;
  }

  void _showSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Content regenerated successfully!'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'View',
          textColor: Colors.white,
          onPressed: () {
            // Switch to PRD tab to show updated content
            _tabController.animateTo(1);
          },
        ),
      ),
    );
  }

  void _saveChanges() async {
    try {
      // Get updated idea from the context (if provider is available)
      Navigator.of(context).pop(_currentIdea);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Changes saved successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      AppLogger.error('Failed to save changes', e);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save changes. Please try again.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _shareIdea() async {
    try {
      final shareText = '''${_currentIdea.title}

${_currentIdea.summary}

Transcript:
${_currentIdea.transcript}

Generated with Fekra - Transform ideas into reality''';

      await Clipboard.setData(ClipboardData(text: shareText));
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Idea copied to clipboard!'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      AppLogger.error('Failed to share idea', e);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to share idea. Please try again.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _duplicateIdea() async {
    try {
      final duplicatedIdea = _currentIdea.copyWith(
        id: '', // Will be generated by the provider
        title: '${_currentIdea.title} (Copy)',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      Navigator.of(context).pop({
        'action': 'duplicate',
        'idea': duplicatedIdea,
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Idea duplicated successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      AppLogger.error('Failed to duplicate idea', e);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to duplicate idea. Please try again.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _deleteIdea() async {
    final confirmed = await _showDeleteConfirmation();
    if (confirmed == true && mounted) {
      try {
        Navigator.of(context).pop({
          'action': 'delete',
          'ideaId': _currentIdea.id,
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Idea deleted successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      } catch (e) {
        AppLogger.error('Failed to delete idea', e);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to delete idea. Please try again.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<bool?> _showDeleteConfirmation() {
    if (!mounted) return Future.value(false);
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Idea'),
        content: Text('Are you sure you want to delete "${_currentIdea.title}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}