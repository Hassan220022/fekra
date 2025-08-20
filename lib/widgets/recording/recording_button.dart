import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/voice_recorder_service.dart';

class RecordingButton extends StatefulWidget {
  final RecordingState recordingState;
  final VoidCallback? onStartRecording;
  final VoidCallback? onStopRecording;
  final VoidCallback? onPauseRecording;
  final VoidCallback? onResumeRecording;
  final double size;

  const RecordingButton({
    super.key,
    required this.recordingState,
    this.onStartRecording,
    this.onStopRecording,
    this.onPauseRecording,
    this.onResumeRecording,
    this.size = 80,
  });

  @override
  State<RecordingButton> createState() => _RecordingButtonState();
}

class _RecordingButtonState extends State<RecordingButton>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _scaleController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(RecordingButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.recordingState == RecordingState.recording && 
        oldWidget.recordingState != RecordingState.recording) {
      _pulseController.repeat(reverse: true);
    } else if (widget.recordingState != RecordingState.recording && 
               oldWidget.recordingState == RecordingState.recording) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _scaleController.forward(),
      onTapUp: (_) => _scaleController.reverse(),
      onTapCancel: () => _scaleController.reverse(),
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_pulseAnimation, _scaleAnimation]),
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: _getGradient(),
                boxShadow: [
                  BoxShadow(
                    color: _getButtonColor().withValues(alpha: 0.3),
                    blurRadius: 20 * _pulseAnimation.value,
                    spreadRadius: 5 * _pulseAnimation.value,
                  ),
                ],
              ),
              child: Icon(
                _getIcon(),
                size: widget.size * 0.4,
                color: Colors.white,
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleTap() {
    switch (widget.recordingState) {
      case RecordingState.idle:
        widget.onStartRecording?.call();
        break;
      case RecordingState.recording:
        widget.onPauseRecording?.call();
        break;
      case RecordingState.paused:
        widget.onResumeRecording?.call();
        break;
      case RecordingState.stopped:
        widget.onStartRecording?.call();
        break;
      case RecordingState.error:
        widget.onStartRecording?.call();
        break;
    }
  }

  IconData _getIcon() {
    switch (widget.recordingState) {
      case RecordingState.idle:
      case RecordingState.stopped:
      case RecordingState.error:
        return Icons.mic;
      case RecordingState.recording:
        return Icons.pause;
      case RecordingState.paused:
        return Icons.play_arrow;
    }
  }

  Color _getButtonColor() {
    switch (widget.recordingState) {
      case RecordingState.idle:
      case RecordingState.stopped:
        return AppColors.primary;
      case RecordingState.recording:
        return AppColors.recordingActive;
      case RecordingState.paused:
        return AppColors.warning;
      case RecordingState.error:
        return AppColors.error;
    }
  }

  Gradient _getGradient() {
    final color = _getButtonColor();
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        color,
        color.withValues(alpha: 0.8),
      ],
    );
  }
}