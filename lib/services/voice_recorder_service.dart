import 'dart:async';
import 'dart:io';
import 'package:record/record.dart';
import '../constants/app_constants.dart';
import '../utils/logger.dart';
import '../utils/app_error.dart';
import '../utils/file_utils.dart';
import 'permission_service.dart';

enum RecordingState {
  idle,
  recording,
  paused,
  stopped,
  error,
}

class RecordingSession {
  final String filePath;
  final DateTime startTime;
  final Duration duration;
  final int fileSize;

  const RecordingSession({
    required this.filePath,
    required this.startTime,
    required this.duration,
    required this.fileSize,
  });
}

abstract class VoiceRecorderService {
  Future<bool> requestPermissions();
  Future<void> startRecording();
  Future<RecordingSession?> stopRecording();
  Future<void> pauseRecording();
  Future<void> resumeRecording();
  Future<void> cancelRecording();
  Stream<RecordingState> get recordingStateStream;
  Stream<Duration> get recordingDurationStream;
  RecordingState get currentState;
  Duration get currentDuration;
  bool get isRecording;
  bool get isPaused;
}

class VoiceRecorderServiceImpl implements VoiceRecorderService {
  final AudioRecorder _recorder = AudioRecorder();
  final PermissionService _permissionService = PermissionService.instance;
  
  final StreamController<RecordingState> _stateController = StreamController<RecordingState>.broadcast();
  final StreamController<Duration> _durationController = StreamController<Duration>.broadcast();
  
  RecordingState _currentState = RecordingState.idle;
  DateTime? _recordingStartTime;
  Timer? _durationTimer;
  String? _currentFilePath;

  @override
  Stream<RecordingState> get recordingStateStream => _stateController.stream;
  
  @override
  Stream<Duration> get recordingDurationStream => _durationController.stream;
  
  @override
  RecordingState get currentState => _currentState;
  
  @override
  Duration get currentDuration {
    if (_recordingStartTime == null) return Duration.zero;
    return DateTime.now().difference(_recordingStartTime!);
  }
  
  @override
  bool get isRecording => _currentState == RecordingState.recording;
  
  @override
  bool get isPaused => _currentState == RecordingState.paused;

  @override
  Future<bool> requestPermissions() async {
    try {
      AppLogger.info('Requesting recording permissions');
      
      final micPermissionGranted = await _permissionService.ensureMicrophonePermission();
      if (!micPermissionGranted) {
        AppLogger.warning('Microphone permission not granted');
        return false;
      }
      
      final storagePermissionGranted = await _permissionService.ensureStoragePermission();
      if (!storagePermissionGranted) {
        AppLogger.warning('Storage permission not granted');
        return false;
      }
      
      AppLogger.info('All recording permissions granted');
      return true;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to request permissions', e, stackTrace);
      return false;
    }
  }

  @override
  Future<void> startRecording() async {
    try {
      AppLogger.info('Starting voice recording');
      
      if (_currentState == RecordingState.recording) {
        AppLogger.warning('Recording already in progress');
        return;
      }
      
      // Check permissions
      final hasPermissions = await requestPermissions();
      if (!hasPermissions) {
        throw AppError.recording(
          message: 'Recording permissions not granted',
          details: 'Microphone or storage permission is required',
        );
      }
      
      // Generate file path
      final audioDir = await FileUtils.getAudioDirectory();
      final fileName = FileUtils.generateAudioFileName();
      _currentFilePath = '${audioDir.path}/$fileName';
      
      // Configure recording
      const config = RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
        numChannels: 1,
      );
      
      // Start recording
      await _recorder.start(config, path: _currentFilePath!);
      
      // Update state
      _recordingStartTime = DateTime.now();
      _updateState(RecordingState.recording);
      
      // Start duration timer
      _startDurationTimer();
      
      AppLogger.info('Voice recording started: $_currentFilePath');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to start recording', e, stackTrace);
      _updateState(RecordingState.error);
      rethrow;
    }
  }

  @override
  Future<RecordingSession?> stopRecording() async {
    try {
      AppLogger.info('Stopping voice recording');
      
      if (_currentState != RecordingState.recording && _currentState != RecordingState.paused) {
        AppLogger.warning('No active recording to stop');
        return null;
      }
      
      // Stop recording
      final path = await _recorder.stop();
      
      // Stop duration timer
      _stopDurationTimer();
      
      // Update state
      _updateState(RecordingState.stopped);
      
      if (path == null || _currentFilePath == null) {
        throw AppError.recording(
          message: 'Recording failed to save',
          details: 'No file path returned from recorder',
        );
      }
      
      // Get file information
      final file = File(_currentFilePath!);
      final fileSize = await file.length();
      final duration = currentDuration;
      final startTime = _recordingStartTime!;
      
      // Validate recording
      if (duration.inSeconds < 1) {
        await file.delete();
        throw AppError.recording(
          message: 'Recording too short',
          details: 'Recording must be at least 1 second long',
        );
      }
      
      if (fileSize > AppConstants.maxAudioFileSizeMB * 1024 * 1024) {
        await file.delete();
        throw AppError.recording(
          message: 'Recording too large',
          details: 'Recording exceeds ${AppConstants.maxAudioFileSizeMB}MB limit',
        );
      }
      
      final session = RecordingSession(
        filePath: _currentFilePath!,
        startTime: startTime,
        duration: duration,
        fileSize: fileSize,
      );
      
      AppLogger.info('Voice recording completed: ${duration.inSeconds}s, ${FileUtils.formatFileSize(fileSize)}');
      
      // Reset state
      _resetRecording();
      
      return session;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to stop recording', e, stackTrace);
      _updateState(RecordingState.error);
      rethrow;
    }
  }

  @override
  Future<void> pauseRecording() async {
    try {
      AppLogger.info('Pausing voice recording');
      
      if (_currentState != RecordingState.recording) {
        AppLogger.warning('No active recording to pause');
        return;
      }
      
      await _recorder.pause();
      _stopDurationTimer();
      _updateState(RecordingState.paused);
      
      AppLogger.info('Voice recording paused');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to pause recording', e, stackTrace);
      _updateState(RecordingState.error);
      rethrow;
    }
  }

  @override
  Future<void> resumeRecording() async {
    try {
      AppLogger.info('Resuming voice recording');
      
      if (_currentState != RecordingState.paused) {
        AppLogger.warning('No paused recording to resume');
        return;
      }
      
      await _recorder.resume();
      _startDurationTimer();
      _updateState(RecordingState.recording);
      
      AppLogger.info('Voice recording resumed');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to resume recording', e, stackTrace);
      _updateState(RecordingState.error);
      rethrow;
    }
  }

  @override
  Future<void> cancelRecording() async {
    try {
      AppLogger.info('Cancelling voice recording');
      
      if (_currentState == RecordingState.idle) {
        AppLogger.warning('No recording to cancel');
        return;
      }
      
      // Stop recording
      await _recorder.stop();
      
      // Delete the file if it exists
      if (_currentFilePath != null) {
        final file = File(_currentFilePath!);
        if (await file.exists()) {
          await file.delete();
          AppLogger.info('Cancelled recording file deleted');
        }
      }
      
      // Reset state
      _resetRecording();
      
      AppLogger.info('Voice recording cancelled');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to cancel recording', e, stackTrace);
      _updateState(RecordingState.error);
      rethrow;
    }
  }

  void _updateState(RecordingState newState) {
    if (_currentState != newState) {
      _currentState = newState;
      _stateController.add(newState);
      AppLogger.info('Recording state changed to: $newState');
    }
  }

  void _startDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final duration = currentDuration;
      _durationController.add(duration);
      
      // Auto-stop if max duration reached
      if (duration.inSeconds >= AppConstants.maxRecordingDurationSeconds) {
        AppLogger.info('Max recording duration reached, stopping automatically');
        stopRecording();
      }
    });
  }

  void _stopDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = null;
  }

  void _resetRecording() {
    _stopDurationTimer();
    _recordingStartTime = null;
    _currentFilePath = null;
    _updateState(RecordingState.idle);
  }

  void dispose() {
    _stopDurationTimer();
    _recorder.dispose();
    _stateController.close();
    _durationController.close();
    AppLogger.info('VoiceRecorderService disposed');
  }
}