import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../utils/date_utils.dart';

class RecordingTimer extends StatelessWidget {
  final Duration duration;
  final bool isRecording;
  final TextStyle? textStyle;

  const RecordingTimer({
    super.key,
    required this.duration,
    required this.isRecording,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Recording indicator dot
        if (isRecording) ...[
          _buildRecordingDot(),
          const SizedBox(width: 8),
        ],
        
        // Timer text
        Text(
          AppDateUtils.formatRecordingDuration(duration),
          style: textStyle ?? Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            fontFeatures: [const FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildRecordingDot() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1000),
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * value),
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: AppColors.recordingActive,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.recordingActive.withValues(alpha: 0.5),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        );
      },
      onEnd: () {
        // This will cause the animation to repeat
      },
    );
  }
}