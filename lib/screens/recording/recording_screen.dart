import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../constants/app_colors.dart';
import '../../services/voice_recorder_service.dart';
import '../../utils/error_handler.dart';
import '../../utils/logger.dart';
import '../../utils/app_error.dart';
import '../../widgets/recording/recording_button.dart';
import '../../widgets/recording/recording_timer.dart';
import '../../widgets/recording/waveform_visualizer.dart';
import '../../widgets/common/loading_overlay.dart';
import '../transcription/transcription_screen.dart';

class RecordingScreen extends StatefulWidget {
  const RecordingScreen({super.key});

  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen> {
  late VoiceRecorderService _recorderService;
  RecordingState _recordingState = RecordingState.idle;
  Duration _recordingDuration = Duration.zero;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _recorderService = VoiceRecorderServiceImpl();
    _setupListeners();
  }

  @override
  void dispose() {
    if (_recorderService is VoiceRecorderServiceImpl) {
      (_recorderService as VoiceRecorderServiceImpl).dispose();
    }
    super.dispose();
  }

  void _setupListeners() {
    _recorderService.recordingStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _recordingState = state;
        });
      }
    });

    _recorderService.recordingDurationStream.listen((duration) {
      if (mounted) {
        setState(() {
          _recordingDuration = duration;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      appBar: AppBar(
        title: const Text('Record Idea'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (_recordingState == RecordingState.recording || 
              _recordingState == RecordingState.paused)
            TextButton(
              onPressed: _handleStopRecording,
              child: const Text('Done'),
            ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        loadingText: 'Processing recording...',
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.largePadding),
            child: Column(
              children: [
                const Spacer(),
                
                // Recording Status
                _buildRecordingStatus(),
                
                const SizedBox(height: AppConstants.largePadding * 2),
                
                // Waveform Visualizer
                _buildWaveformVisualizer(),
                
                const SizedBox(height: AppConstants.largePadding * 2),
                
                // Recording Timer
                _buildRecordingTimer(),
                
                const SizedBox(height: AppConstants.largePadding * 2),
                
                // Recording Button
                _buildRecordingButton(),
                
                const SizedBox(height: AppConstants.largePadding),
                
                // Action Buttons
                _buildActionButtons(),
                
                const Spacer(),
                
                // Instructions
                _buildInstructions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (_recordingState) {
      case RecordingState.recording:
        return AppColors.recordingActive.withValues(alpha: 0.05);
      case RecordingState.paused:
        return AppColors.warning.withValues(alpha: 0.05);
      case RecordingState.error:
        return AppColors.error.withValues(alpha: 0.05);
      default:
        return AppColors.background;
    }
  }

  Widget _buildRecordingStatus() {
    String statusText;
    Color statusColor;
    
    switch (_recordingState) {
      case RecordingState.idle:
        statusText = 'Ready to record';
        statusColor = AppColors.textSecondary;
        break;
      case RecordingState.recording:
        statusText = 'Recording...';
        statusColor = AppColors.recordingActive;
        break;
      case RecordingState.paused:
        statusText = 'Paused';
        statusColor = AppColors.warning;
        break;
      case RecordingState.stopped:
        statusText = 'Recording complete';
        statusColor = AppColors.success;
        break;
      case RecordingState.error:
        statusText = 'Recording error';
        statusColor = AppColors.error;
        break;
    }
    
    return Text(
      statusText,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: statusColor,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildWaveformVisualizer() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.largePadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(
          color: _recordingState == RecordingState.recording
              ? AppColors.recordingActive.withValues(alpha: 0.3)
              : AppColors.textHint.withValues(alpha: 0.2),
        ),
      ),
      child: Center(
        child: WaveformVisualizer(
          isRecording: _recordingState == RecordingState.recording,
          amplitude: 0.7,
          color: _recordingState == RecordingState.recording 
              ? AppColors.recordingActive 
              : AppColors.textHint,
        ),
      ),
    );
  }

  Widget _buildRecordingTimer() {
    return RecordingTimer(
      duration: _recordingDuration,
      isRecording: _recordingState == RecordingState.recording,
    );
  }

  Widget _buildRecordingButton() {
    return RecordingButton(
      recordingState: _recordingState,
      onStartRecording: _handleStartRecording,
      onStopRecording: _handleStopRecording,
      onPauseRecording: _handlePauseRecording,
      onResumeRecording: _handleResumeRecording,
      size: 100,
    );
  }

  Widget _buildActionButtons() {
    if (_recordingState == RecordingState.idle || _recordingState == RecordingState.error) {
      return const SizedBox.shrink();
    }
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Cancel Button
        OutlinedButton.icon(
          onPressed: _handleCancelRecording,
          icon: const Icon(Icons.close),
          label: const Text('Cancel'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error),
          ),
        ),
        
        // Stop Button (if recording or paused)
        if (_recordingState == RecordingState.recording || 
            _recordingState == RecordingState.paused)
          ElevatedButton.icon(
            onPressed: _handleStopRecording,
            icon: const Icon(Icons.stop),
            label: const Text('Stop'),
          ),
      ],
    );
  }

  Widget _buildInstructions() {
    String instructionText;
    
    switch (_recordingState) {
      case RecordingState.idle:
        instructionText = 'Tap the microphone to start recording your idea. Speak clearly and describe your concept in detail.';
        break;
      case RecordingState.recording:
        instructionText = 'Speak naturally about your idea. Tap pause to take a break or stop when finished.';
        break;
      case RecordingState.paused:
        instructionText = 'Recording paused. Tap the play button to continue or stop to finish.';
        break;
      case RecordingState.stopped:
        instructionText = 'Recording complete! Your idea will be transcribed and analyzed.';
        break;
      case RecordingState.error:
        instructionText = 'Something went wrong. Please try recording again.';
        break;
    }
    
    return Text(
      instructionText,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: AppColors.textSecondary,
      ),
      textAlign: TextAlign.center,
    );
  }

  Future<void> _handleStartRecording() async {
    try {
      setState(() => _isLoading = true);
      await _recorderService.startRecording();
      AppLogger.info('Recording started successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to start recording', e, stackTrace);
      if (mounted) {
        ErrorHandler.handleError(
          e is AppError ? e : AppError.recording(
            message: 'Failed to start recording',
            details: e.toString(),
          ),
          context: context,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleStopRecording() async {
    try {
      setState(() => _isLoading = true);
      final session = await _recorderService.stopRecording();
      
      if (session != null) {
        AppLogger.info('Recording stopped successfully');
        
        if (mounted) {
          // Navigate to transcription screen
          final result = await Navigator.of(context).push<Map<String, dynamic>>(
            MaterialPageRoute(
              builder: (context) => TranscriptionScreen(recordingSession: session),
            ),
          );
          
          // Return the result to the previous screen
          if (mounted) {
            Navigator.of(context).pop(result);
          }
        }
      }
    } catch (e, stackTrace) {
      AppLogger.error('Failed to stop recording', e, stackTrace);
      if (mounted) {
        ErrorHandler.handleError(
          e is AppError ? e : AppError.recording(
            message: 'Failed to stop recording',
            details: e.toString(),
          ),
          context: context,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handlePauseRecording() async {
    try {
      await _recorderService.pauseRecording();
      AppLogger.info('Recording paused successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to pause recording', e, stackTrace);
      if (mounted) {
        ErrorHandler.handleError(
          e is AppError ? e : AppError.recording(
            message: 'Failed to pause recording',
            details: e.toString(),
          ),
          context: context,
        );
      }
    }
  }

  Future<void> _handleResumeRecording() async {
    try {
      await _recorderService.resumeRecording();
      AppLogger.info('Recording resumed successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to resume recording', e, stackTrace);
      if (mounted) {
        ErrorHandler.handleError(
          e is AppError ? e : AppError.recording(
            message: 'Failed to resume recording',
            details: e.toString(),
          ),
          context: context,
        );
      }
    }
  }

  Future<void> _handleCancelRecording() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Recording'),
        content: const Text('Are you sure you want to cancel this recording? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep Recording'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Cancel Recording'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _recorderService.cancelRecording();
        AppLogger.info('Recording cancelled successfully');
        if (mounted) {
          Navigator.of(context).pop();
        }
      } catch (e, stackTrace) {
        AppLogger.error('Failed to cancel recording', e, stackTrace);
        if (mounted) {
          ErrorHandler.handleError(
            e is AppError ? e : AppError.recording(
              message: 'Failed to cancel recording',
              details: e.toString(),
            ),
            context: context,
          );
        }
      }
    }
  }
}