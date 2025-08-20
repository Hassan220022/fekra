import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_constants.dart';
import '../../constants/app_colors.dart';
import '../../models/transcription_result.dart';
import '../../models/idea.dart';
import '../../services/voice_recorder_service.dart';
import '../../services/whisper_transcription_service.dart';
import '../../providers/auth_provider.dart';
import '../../utils/error_handler.dart';
import '../../utils/logger.dart';
import '../../utils/app_error.dart';
import '../../widgets/transcription/transcription_editor.dart';
import '../../widgets/common/loading_overlay.dart';

class TranscriptionScreen extends StatefulWidget {
  final RecordingSession recordingSession;

  const TranscriptionScreen({
    super.key,
    required this.recordingSession,
  });

  @override
  State<TranscriptionScreen> createState() => _TranscriptionScreenState();
}

class _TranscriptionScreenState extends State<TranscriptionScreen> {
  final WhisperTranscriptionService _transcriptionService = WhisperTranscriptionServiceImpl();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  TranscriptionResult? _transcriptionResult;
  String _editedText = '';
  bool _isTranscribing = false;
  bool _hasEditedText = false;

  @override
  void initState() {
    super.initState();
    _startTranscription();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Transcription'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (_transcriptionResult != null && !_isTranscribing)
            TextButton(
              onPressed: _proceedToNextStep,
              child: const Text('Continue'),
            ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _isTranscribing,
        loadingText: 'Transcribing your audio...',
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Recording info
                _buildRecordingInfo(),
                
                const SizedBox(height: AppConstants.largePadding),
                
                // Transcription status
                _buildTranscriptionStatus(),
                
                const SizedBox(height: AppConstants.defaultPadding),
                
                // Transcription editor
                if (_transcriptionResult != null || _hasEditedText)
                  _buildTranscriptionEditor(),
                
                const SizedBox(height: AppConstants.largePadding),
                
                // Action buttons
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecordingInfo() {
    final session = widget.recordingSession;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.audiotrack,
                  color: AppColors.primary,
                ),
                
                const SizedBox(width: AppConstants.smallPadding),
                
                Text(
                  'Recording Details',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppConstants.defaultPadding),
            
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    icon: Icons.timer,
                    label: 'Duration',
                    value: '${session.duration.inMinutes}:${(session.duration.inSeconds % 60).toString().padLeft(2, '0')}',
                  ),
                ),
                
                Expanded(
                  child: _buildInfoItem(
                    icon: Icons.storage,
                    label: 'Size',
                    value: '${(session.fileSize / (1024 * 1024)).toStringAsFixed(1)} MB',
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppConstants.smallPadding),
            
            _buildInfoItem(
              icon: Icons.access_time,
              label: 'Recorded',
              value: _formatDateTime(session.startTime),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.textSecondary,
        ),
        
        const SizedBox(width: AppConstants.smallPadding),
        
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTranscriptionStatus() {
    if (_isTranscribing) {
      return Container(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
            
            const SizedBox(width: AppConstants.defaultPadding),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transcribing Audio',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  
                  Text(
                    'Using OpenAI Whisper for high-accuracy transcription...',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    
    if (_transcriptionResult?.hasError == true) {
      return Container(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          border: Border.all(
            color: AppColors.error.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.error,
            ),
            
            const SizedBox(width: AppConstants.defaultPadding),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transcription Failed',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  
                  Text(
                    _transcriptionResult?.errorMessage ?? 'Unknown error occurred',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    
    if (_transcriptionResult != null) {
      return Container(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          border: Border.all(
            color: AppColors.success.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: AppColors.success,
            ),
            
            const SizedBox(width: AppConstants.defaultPadding),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transcription Complete',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  
                  Text(
                    'You can now review and edit the transcription below.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    
    return const SizedBox.shrink();
  }

  Widget _buildTranscriptionEditor() {
    return TranscriptionEditor(
      transcriptionResult: _transcriptionResult,
      initialText: _editedText,
      onTextChanged: (text) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _editedText = text;
              _hasEditedText = true;
            });
          }
        });
      },
      onRetryTranscription: _retryTranscription,
      isEditable: true,
      showStats: true,
    );
  }

  Widget _buildActionButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_transcriptionResult?.hasError == true) ...[
          ElevatedButton.icon(
            onPressed: _retryTranscription,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry Transcription'),
          ),
          
          const SizedBox(height: AppConstants.defaultPadding),
          
          OutlinedButton.icon(
            onPressed: _editManually,
            icon: const Icon(Icons.edit),
            label: const Text('Edit Manually'),
          ),
        ] else if (_transcriptionResult != null) ...[
          ElevatedButton.icon(
            onPressed: _proceedToNextStep,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Generate PRD'),
          ),
          
          const SizedBox(height: AppConstants.defaultPadding),
          
          OutlinedButton.icon(
            onPressed: _retryTranscription,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry Transcription'),
          ),
        ],
        
        const SizedBox(height: AppConstants.defaultPadding),
        
        TextButton.icon(
          onPressed: _goBack,
          icon: const Icon(Icons.arrow_back),
          label: const Text('Back to Recording'),
        ),
      ],
    );
  }

  Future<void> _startTranscription() async {
    setState(() {
      _isTranscribing = true;
    });

    try {
      AppLogger.info('Starting transcription for: ${widget.recordingSession.filePath}');
      
      final result = await _transcriptionService.transcribeAudio(
        widget.recordingSession.filePath,
      );
      
      setState(() {
        _transcriptionResult = result;
        _editedText = result.text;
        _hasEditedText = false;
      });
      
      if (result.isSuccess) {
        AppLogger.info('Transcription completed successfully');
        _showSuccessMessage();
      } else {
        AppLogger.warning('Transcription failed: ${result.errorMessage}');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Transcription error', e, stackTrace);
      
      setState(() {
        _transcriptionResult = TranscriptionResult.failure(
          errorMessage: 'Transcription failed: ${e.toString()}',
        );
      });
      
      if (mounted) {
        ErrorHandler.handleError(
          e is AppError ? e : AppError.transcription(
            message: 'Transcription failed',
            details: e.toString(),
          ),
          context: context,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isTranscribing = false;
        });
      }
    }
  }

  Future<void> _retryTranscription() async {
    setState(() {
      _transcriptionResult = null;
      _editedText = '';
      _hasEditedText = false;
    });
    
    await _startTranscription();
  }

  void _editManually() {
    setState(() {
      _editedText = '';
      _hasEditedText = true;
    });
  }

  void _proceedToNextStep() {
    final finalText = _hasEditedText ? _editedText : (_transcriptionResult?.text ?? '');

    if (finalText.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide some text before continuing.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    // Create an Idea object from the transcription
    final preview = finalText.length > 50 ? finalText.substring(0, 50) : finalText;
    AppLogger.info('Creating idea from transcription: $preview...');

    final idea = _createIdeaFromTranscription(finalText);

    Navigator.of(context).pop({
      'idea': idea,
      'transcription': finalText,
      'recordingSession': widget.recordingSession,
      'transcriptionResult': _transcriptionResult,
    });
  }

  void _goBack() {
    Navigator.of(context).pop();
  }

  void _showSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(AppConstants.transcriptionCompleteMessage),
        backgroundColor: AppColors.success,
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} hours ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  Idea _createIdeaFromTranscription(String transcription) {
    final now = DateTime.now();
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.user?.id ?? 'anonymous';

    // Generate a simple title from the first few words of the transcription
    final words = transcription.trim().split(' ');
    final title = words.take(6).join(' ').replaceAll(RegExp(r'[^\w\s]'), '');
    final finalTitle = title.isEmpty ? 'Voice Idea' : title;

    // Generate a simple summary (first sentence or first 100 characters)
    String summary = transcription.trim();
    final firstSentence = summary.split('.').first;
    if (firstSentence.length < summary.length && firstSentence.length > 10) {
      summary = '$firstSentence.';
    } else if (summary.length > 100) {
      summary = '${summary.substring(0, 97)}...';
    }

    return Idea(
      id: '', // Empty ID - will be set by database
      title: finalTitle,
      transcript: transcription,
      summary: summary,
      audioFilePath: widget.recordingSession.filePath,
      transcriptionResult: _transcriptionResult,
      status: IdeaStatus.draft,
      createdAt: now,
      updatedAt: now,
      userId: userId,
    );
  }
}