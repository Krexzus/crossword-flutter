import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';

/// Servicio para gestionar la reproducción de sonidos en el juego
/// Usa archivos WAV para efectos de sonido y música de fondo
class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  // Players independientes para cada tipo de sonido
  final AudioPlayer _selectPlayer = AudioPlayer();
  final AudioPlayer _errorPlayer = AudioPlayer();
  final AudioPlayer _victoryPlayer = AudioPlayer();
  final AudioPlayer _generatingPlayer = AudioPlayer();
  
  // Player separado para música de fondo
  final AudioPlayer _musicPlayer = AudioPlayer();
  
  bool _soundEnabled = true;
  bool _musicEnabled = true;

  /// Obtener/establecer si los sonidos están habilitados
  bool get soundEnabled => _soundEnabled;
  set soundEnabled(bool value) => _soundEnabled = value;
  
  /// Obtener/establecer si la música está habilitada
  bool get musicEnabled => _musicEnabled;
  set musicEnabled(bool value) {
    _musicEnabled = value;
    if (value) {
      playBackgroundMusic();
    } else {
      stopBackgroundMusic();
    }
  }

  /// Inicializar el servicio de audio
  Future<void> initialize() async {
    try {
      // Configurar players de efectos de sonido sin audio focus
      // Esto evita que pausenten la música de fondo
      await _selectPlayer.setAudioContext(AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.none, // No solicitar audio focus
        ),
      ));
      await _selectPlayer.setReleaseMode(ReleaseMode.stop);
      await _selectPlayer.setVolume(0.8);
      
      await _errorPlayer.setAudioContext(AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.none,
        ),
      ));
      await _errorPlayer.setReleaseMode(ReleaseMode.stop);
      await _errorPlayer.setVolume(0.8);
      
      await _victoryPlayer.setAudioContext(AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.none,
        ),
      ));
      await _victoryPlayer.setReleaseMode(ReleaseMode.stop);
      await _victoryPlayer.setVolume(1.0);
      
      await _generatingPlayer.setAudioContext(AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.none,
        ),
      ));
      await _generatingPlayer.setReleaseMode(ReleaseMode.stop);
      await _generatingPlayer.setVolume(0.6);
      
      // Configurar player de música de fondo CON audio focus
      // Este mantiene el foco principal
      await _musicPlayer.setAudioContext(AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.gain, // Mantener audio focus
        ),
      ));
      await _musicPlayer.setReleaseMode(ReleaseMode.loop); // Loop infinito
      await _musicPlayer.setVolume(0.25); // Volumen más bajo para que no compita con los efectos
      
      debugPrint('🔊 Audio service initialized (WAV files + background music)');
      
      // Iniciar música de fondo automáticamente
      await playBackgroundMusic();
    } catch (e) {
      debugPrint('⚠️ Error initializing audio service: $e');
    }
  }
  
  /// Reproducir música de fondo en loop
  Future<void> playBackgroundMusic() async {
    if (!_musicEnabled) return;
    try {
      debugPrint('🎵 Starting background music');
      await _musicPlayer.play(AssetSource('sounds/background_music.wav'));
    } catch (e) {
      debugPrint('⚠️ Error playing background music: $e');
    }
  }
  
  /// Detener música de fondo
  Future<void> stopBackgroundMusic() async {
    try {
      await _musicPlayer.stop();
      debugPrint('🎵 Background music stopped');
    } catch (e) {
      debugPrint('⚠️ Error stopping background music: $e');
    }
  }

  /// Reproducir sonido de selección de palabra
  Future<void> playSelectSound() async {
    if (!_soundEnabled) return;
    try {
      debugPrint('🔊 Playing select sound');
      // No hacemos stop, permitimos que se solape si se toca rápido
      await _selectPlayer.play(AssetSource('sounds/select.wav'));
    } catch (e) {
      debugPrint('⚠️ Error playing select sound: $e');
    }
  }

  /// Reproducir sonido de error
  Future<void> playErrorSound() async {
    if (!_soundEnabled) return;
    try {
      debugPrint('🔊 Playing error sound');
      await _errorPlayer.play(AssetSource('sounds/error.wav'));
    } catch (e) {
      debugPrint('⚠️ Error playing error sound: $e');
    }
  }

  /// Reproducir sonido de victoria
  Future<void> playVictorySound() async {
    if (!_soundEnabled) return;
    try {
      debugPrint('🔊 Playing victory sound');
      await _victoryPlayer.play(AssetSource('sounds/victory.wav'));
    } catch (e) {
      debugPrint('⚠️ Error playing victory sound: $e');
    }
  }

  /// Reproducir sonido durante la generación
  Future<void> playGeneratingSound() async {
    if (!_soundEnabled) return;
    try {
      await _generatingPlayer.play(AssetSource('sounds/generating.wav'));
    } catch (e) {
      debugPrint('⚠️ Error playing generating sound: $e');
    }
  }

  /// Limpiar recursos
  Future<void> dispose() async {
    await _selectPlayer.dispose();
    await _errorPlayer.dispose();
    await _victoryPlayer.dispose();
    await _generatingPlayer.dispose();
    await _musicPlayer.dispose();
  }
}
