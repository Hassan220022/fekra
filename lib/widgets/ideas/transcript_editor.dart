import 'package:flutter/material.dart';
import '../../models/idea.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';

class TranscriptEditor extends StatefulWidget {
  final Idea idea;
  final bool isEditing;
  final Function(String) onTranscriptChanged;
  final VoidCallback? onRegeneratePressed;

  const TranscriptEditor({
    super.key,
    required this.idea,
    required this.isEditing,
    required this.onTranscriptChanged,
    this.onRegeneratePressed,
  });

  @override
  State<TranscriptEditor> createState() => _TranscriptEditorState();
}

class _TranscriptEditorState extends State<TranscriptEditor> {
  late TextEditingController _controller;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.idea.transcript);
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final hasChanges = _controller.text != widget.idea.transcript;
    if (hasChanges != _hasChanges) {
      setState(() {
        _hasChanges = hasChanges;
      });
    }
    widget.onTranscriptChanged(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with regenerate button
          Row(
            children: [
              Text(
                'Transcript',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (_hasChanges && widget.onRegeneratePressed != null)
                OutlinedButton.icon(
                  onPressed: widget.onRegeneratePressed,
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

          const SizedBox(height: AppConstants.defaultPadding),

          // Transcript editor
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              ),
              child: TextField(
                controller: _controller,
                enabled: widget.isEditing,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  hintText: widget.isEditing
                      ? 'Edit your transcript here...'
                      : 'Transcript content',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(AppConstants.defaultPadding),
                ),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ),

          if (_hasChanges) ...[
            const SizedBox(height: AppConstants.smallPadding),
            Container(
              padding: const EdgeInsets.all(AppConstants.smallPadding),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppConstants.borderRadius / 2),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: AppConstants.smallPadding),
                  Expanded(
                    child: Text(
                      'You have unsaved changes. Regenerate to update PRD and implementation guide.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}