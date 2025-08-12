import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class AudioService {
  static AudioPlayer? _audioPlayer;
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    _audioPlayer = AudioPlayer();
    _isInitialized = true;
  }

  static Future<String?> generateAudioFromText(String text, String fileName) async {
    try {
      // For now, we'll use a placeholder approach
      // In a real implementation, you'd integrate with a TTS service like:
      // - Google Cloud Text-to-Speech
      // - Amazon Polly
      // - OpenAI TTS
      // - Microsoft Azure Speech Service
      
      // This is a placeholder that creates a dummy audio file
      // You'll need to replace this with actual TTS implementation
      final directory = await getApplicationDocumentsDirectory();
      final audioPath = '${directory.path}/$fileName.mp3';
      
      // Placeholder: create a dummy file
      final file = File(audioPath);
      if (!await file.exists()) {
        await file.create(recursive: true);
        // In real implementation, this would be the actual audio data
        await file.writeAsBytes([]);
      }
      
      return audioPath;
    } catch (e) {
      print('Error generating audio: $e');
      return null;
    }
  }

  static Future<void> playAudio(String audioPath) async {
    if (_audioPlayer == null) return;
    
    try {
      await _audioPlayer!.play(DeviceFileSource(audioPath));
    } catch (e) {
      print('Error playing audio: $e');
    }
  }

  static Future<void> pauseAudio() async {
    if (_audioPlayer == null) return;
    
    try {
      await _audioPlayer!.pause();
    } catch (e) {
      print('Error pausing audio: $e');
    }
  }

  static Future<void> resumeAudio() async {
    if (_audioPlayer == null) return;
    
    try {
      await _audioPlayer!.resume();
    } catch (e) {
      print('Error resuming audio: $e');
    }
  }

  static Future<void> stopAudio() async {
    if (_audioPlayer == null) return;
    
    try {
      await _audioPlayer!.stop();
    } catch (e) {
      print('Error stopping audio: $e');
    }
  }

  static Future<void> seekTo(Duration position) async {
    if (_audioPlayer == null) return;
    
    try {
      await _audioPlayer!.seek(position);
    } catch (e) {
      print('Error seeking audio: $e');
    }
  }

  static Stream<Duration> get positionStream {
    return _audioPlayer?.onPositionChanged ?? Stream.empty();
  }

  static Stream<Duration> get durationStream {
    return _audioPlayer?.onDurationChanged ?? Stream.empty();
  }

  static Stream<PlayerState> get playerStateStream {
    return _audioPlayer?.onPlayerStateChanged ?? Stream.empty();
  }

  static Future<Duration?> get currentPosition async {
    if (_audioPlayer == null) return null;
    try {
      return await _audioPlayer!.getCurrentPosition();
    } catch (e) {
      print('Error getting current position: $e');
      return null;
    }
  }

  static Future<Duration?> get totalDuration async {
    if (_audioPlayer == null) return null;
    try {
      return await _audioPlayer!.getDuration();
    } catch (e) {
      print('Error getting duration: $e');
      return null;
    }
  }

  static bool get isPlaying {
    return _audioPlayer?.state == PlayerState.playing;
  }

  static bool get isPaused {
    return _audioPlayer?.state == PlayerState.paused;
  }

  static bool get isStopped {
    return _audioPlayer?.state == PlayerState.stopped;
  }

  static Future<void> dispose() async {
    await _audioPlayer?.dispose();
    _audioPlayer = null;
    _isInitialized = false;
  }

  // Helper method to format duration for display
  static String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
} 