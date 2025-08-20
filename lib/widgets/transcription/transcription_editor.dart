import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../constants/app_colors.dart';
import '../../models/transcription_result.dart';
import '../../utils/validators.dart';

class TranscriptionEditor extends StatefulWidget {
  final TranscriptionResult? transcriptionResult;
  final String? initialText;
  final Function(String)? onTextChanged;
  final VoidCallback? onRetryTranscription;
  final bool isEditable;
  final bool showStats;

  const TranscriptionEditor({
    super.key,
    this.transcriptionResult,
    this.initialText,
    this.onTextChanged,
    this.onRetryTranscription,
    this.isEditable = true,
    this.showStats = true,
  });

  @override
  State<TranscriptionEditor> createState() => _TranscriptionEditorState();
}

class _TranscriptionEditorState extends State<TranscriptionEditor> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.transcriptionResult?.text ?? widget.initialText ?? '',
    );
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(TranscriptionEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.transcriptionResult?.text != oldWidget.transcriptionResult?.text ||
        widget.initialText != oldWidget.initialText) {
      final newText = widget.transcriptionResult?.text ?? widget.initialText ?? '';
      if (_controller.text != newText) {
        _controller.text = newText;
        _hasUnsavedChanges = false;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final currentText = _controller.text;
    final originalText = widget.transcriptionResult?.text ?? widget.initialText ?? '';
    
    setState(() {
      _hasUnsavedChanges = currentText != originalText;
    });
    
    widget.onTextChanged?.call(currentText);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header with confidence indicator
        if (widget.transcriptionResult != null) ...[
          _buildTranscriptionHeader(),
          const SizedBox(height: AppConstants.defaultPadding),
        ],
        
        // Text editor
        _buildTextEditor(),
        
        // Stats and actions
        if (widget.showStats) ...[
          const SizedBox(height: AppConstants.defaultPadding),
          _buildStatsAndActions(),
        ],
      ],
    );
  }

  Widget _buildTranscriptionHeader() {
    final result = widget.transcriptionResult!;
    
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: _getConfidenceColor().withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(
          color: _getConfidenceColor().withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _getConfidenceIcon(),
            color: _getConfidenceColor(),
            size: 20,
          ),
          
          const SizedBox(width: AppConstants.smallPadding),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getConfidenceText(),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: _getConfidenceColor(),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                
                Text(
                  'Confidence: ${(result.confidence * 100).toStringAsFixed(1)}%',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          if (widget.onRetryTranscription != null)
            IconButton(
              onPressed: widget.onRetryTranscription,
              icon: const Icon(Icons.refresh),
              tooltip: 'Retry transcription',
            ),
        ],
      ),
    );
  }

  Widget _buildTextEditor() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(
          color: _hasUnsavedChanges
              ? AppColors.warning.withValues(alpha: 0.5)
              : AppColors.textHint.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Editor header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding,
              vertical: AppConstants.smallPadding,
            ),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppConstants.borderRadius),
                topRight: Radius.circular(AppConstants.borderRadius),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.edit_outlined,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                
                const SizedBox(width: AppConstants.smallPadding),
                
                Text(
                  widget.isEditable ? 'Edit transcription' : 'Transcription',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                
                const Spacer(),
                
                if (_hasUnsavedChanges)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Edited',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          // Text field
          TextFormField(
            controller: _controller,
            focusNode: _focusNode,
            enabled: widget.isEditable,
            maxLines: null,
            minLines: 6,
            textInputAction: TextInputAction.newline,
            validator: Validators.validateTranscript,
            decoration: const InputDecoration(
              hintText: 'Your transcribed text will appear here...',
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(AppConstants.defaultPadding),
            ),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsAndActions() {
    final text = _controller.text;
    final wordCount = text.isEmpty ? 0 : text.split(' ').length;
    final charCount = text.length;
    
    return Row(
      children: [
        // Stats
        Expanded(
          child: Wrap(
            spacing: AppConstants.defaultPadding,
            children: [
              _buildStatChip(
                icon: Icons.text_fields,
                label: '$wordCount words',
              ),
              _buildStatChip(
                icon: Icons.format_size,
                label: '$charCount characters',
              ),
              if (widget.transcriptionResult != null)
                _buildStatChip(
                  icon: Icons.timer,
                  label: '${widget.transcriptionResult!.duration.inSeconds}s',
                ),
            ],
          ),
        ),
        
        // Actions
        if (widget.isEditable) ...[
          IconButton(
            onPressed: _controller.text.isEmpty ? null : _clearText,
            icon: const Icon(Icons.clear),
            tooltip: 'Clear text',
          ),
          
          IconButton(
            onPressed: _focusEditor,
            icon: const Icon(Icons.edit),
            tooltip: 'Focus editor',
          ),
        ],
      ],
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
  }) {
    return Chip(
      avatar: Icon(
        icon,
        size: 16,
        color: AppColors.textSecondary,
      ),
      label: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      backgroundColor: AppColors.background,
      side: BorderSide.none,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Color _getConfidenceColor() {
    final result = widget.transcriptionResult;
    if (result == null) return AppColors.textSecondary;
    
    if (result.isHighConfidence) {
      return AppColors.success;
    } else if (result.isLowConfidence) {
      return AppColors.error;
    } else {
      return AppColors.warning;
    }
  }

  IconData _getConfidenceIcon() {
    final result = widget.transcriptionResult;
    if (result == null) return Icons.help_outline;
    
    if (result.isHighConfidence) {
      return Icons.check_circle_outline;
    } else if (result.isLowConfidence) {
      return Icons.error_outline;
    } else {
      return Icons.warning_amber_outlined;
    }
  }

  String _getConfidenceText() {
    final result = widget.transcriptionResult;
    if (result == null) return 'No transcription';
    
    if (result.isHighConfidence) {
      return 'High confidence transcription';
    } else if (result.isLowConfidence) {
      return 'Low confidence transcription';
    } else {
      return 'Medium confidence transcription';
    }
  }

  void _clearText() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Text'),
        content: const Text('Are you sure you want to clear all text? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _controller.clear();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _focusEditor() {
    _focusNode.requestFocus();
  }

  // Public methods for external control
  void setText(String text) {
    _controller.text = text;
  }

  String get text => _controller.text;
  
  bool get hasUnsavedChanges => _hasUnsavedChanges;
  
  void markAsSaved() {
    setState(() {
      _hasUnsavedChanges = false;
    });
  }
}