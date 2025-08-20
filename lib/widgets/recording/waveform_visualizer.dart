import 'dart:math';
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class WaveformVisualizer extends StatefulWidget {
  final bool isRecording;
  final double amplitude;
  final Color? color;
  final double height;
  final int barCount;

  const WaveformVisualizer({
    super.key,
    required this.isRecording,
    this.amplitude = 0.5,
    this.color,
    this.height = 60,
    this.barCount = 20,
  });

  @override
  State<WaveformVisualizer> createState() => _WaveformVisualizerState();
}

class _WaveformVisualizerState extends State<WaveformVisualizer>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  final List<double> _barHeights = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    
    // Initialize bar heights
    for (int i = 0; i < widget.barCount; i++) {
      _barHeights.add(0.1);
    }
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    
    _animationController.addListener(() {
      if (widget.isRecording) {
        _updateWaveform();
      }
    });
  }

  @override
  void didUpdateWidget(WaveformVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.isRecording && !oldWidget.isRecording) {
      _startAnimation();
    } else if (!widget.isRecording && oldWidget.isRecording) {
      _stopAnimation();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _startAnimation() {
    _animationController.repeat();
  }

  void _stopAnimation() {
    _animationController.stop();
    setState(() {
      for (int i = 0; i < _barHeights.length; i++) {
        _barHeights[i] = 0.1;
      }
    });
  }

  void _updateWaveform() {
    setState(() {
      for (int i = 0; i < _barHeights.length; i++) {
        // Create a more natural waveform pattern
        final baseAmplitude = widget.amplitude * 0.8;
        final randomVariation = _random.nextDouble() * 0.4;
        final centerDistance = (i - widget.barCount / 2).abs() / (widget.barCount / 2);
        final centerBoost = 1.0 - (centerDistance * 0.3);
        
        _barHeights[i] = (baseAmplitude + randomVariation) * centerBoost;
        _barHeights[i] = _barHeights[i].clamp(0.1, 1.0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: widget.height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(widget.barCount, (index) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 3,
            height: widget.height * _barHeights[index],
            decoration: BoxDecoration(
              color: widget.color ?? AppColors.waveform,
              borderRadius: BorderRadius.circular(1.5),
            ),
          );
        }),
      ),
    );
  }
}