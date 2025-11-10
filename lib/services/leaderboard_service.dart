import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Modelo para un registro del leaderboard
class LeaderboardEntry {
  final int id;
  final String playerName;
  final int timeSeconds;
  final String puzzleSize;
  final int puzzleWidth;
  final int puzzleHeight;
  final int totalWords;
  final String? startingLetter;
  final DateTime completedAt;

  LeaderboardEntry({
    required this.id,
    required this.playerName,
    required this.timeSeconds,
    required this.puzzleSize,
    required this.puzzleWidth,
    required this.puzzleHeight,
    required this.totalWords,
    this.startingLetter,
    required this.completedAt,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      id: json['id'] as int,
      playerName: json['player_name'] as String,
      timeSeconds: json['time_seconds'] as int,
      puzzleSize: json['puzzle_size'] as String,
      puzzleWidth: json['puzzle_width'] as int,
      puzzleHeight: json['puzzle_height'] as int,
      totalWords: json['total_words'] as int,
      startingLetter: json['starting_letter'] as String?,
      completedAt: DateTime.parse(json['completed_at'] as String),
    );
  }

  /// Formato del tiempo como MM:SS
  String get formattedTime {
    final minutes = timeSeconds ~/ 60;
    final seconds = timeSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

/// Servicio para manejar el leaderboard en Supabase
class LeaderboardService {
  final SupabaseClient _supabase;

  LeaderboardService() : _supabase = Supabase.instance.client;

  /// Guardar un nuevo record
  Future<bool> saveRecord({
    required String playerName,
    required int timeSeconds,
    required String puzzleSize,
    required int puzzleWidth,
    required int puzzleHeight,
    required int totalWords,
    String? startingLetter,
  }) async {
    try {
      await _supabase.from('leaderboard').insert({
        'player_name': playerName,
        'time_seconds': timeSeconds,
        'puzzle_size': puzzleSize,
        'puzzle_width': puzzleWidth,
        'puzzle_height': puzzleHeight,
        'total_words': totalWords,
        'starting_letter': startingLetter,
      });

      debugPrint('✅ Record guardado: $playerName - ${_formatTime(timeSeconds)}');
      return true;
    } catch (e) {
      debugPrint('❌ Error al guardar record: $e');
      return false;
    }
  }

  /// Obtener top 10 global
  Future<List<LeaderboardEntry>> getTopPlayers({int limit = 10}) async {
    try {
      final response = await _supabase
          .from('leaderboard')
          .select()
          .order('time_seconds', ascending: true)
          .limit(limit);

      return (response as List)
          .map((item) => LeaderboardEntry.fromJson(item))
          .toList();
    } catch (e) {
      debugPrint('❌ Error al obtener top players: $e');
      return [];
    }
  }

  /// Obtener top 10 por tamaño de puzzle
  Future<List<LeaderboardEntry>> getTopPlayersBySize(
    String puzzleSize, {
    int limit = 10,
  }) async {
    try {
      final response = await _supabase
          .from('leaderboard')
          .select()
          .eq('puzzle_size', puzzleSize)
          .order('time_seconds', ascending: true)
          .limit(limit);

      return (response as List)
          .map((item) => LeaderboardEntry.fromJson(item))
          .toList();
    } catch (e) {
      debugPrint('❌ Error al obtener top players por tamaño: $e');
      return [];
    }
  }

  /// Obtener el mejor tiempo de un jugador
  Future<LeaderboardEntry?> getPlayerBestTime(String playerName) async {
    try {
      final response = await _supabase
          .from('leaderboard')
          .select()
          .eq('player_name', playerName)
          .order('time_seconds', ascending: true)
          .limit(1);

      if (response.isEmpty) return null;

      return LeaderboardEntry.fromJson(response.first);
    } catch (e) {
      debugPrint('❌ Error al obtener mejor tiempo del jugador: $e');
      return null;
    }
  }

  /// Obtener records recientes (últimos 20)
  Future<List<LeaderboardEntry>> getRecentRecords({int limit = 20}) async {
    try {
      final response = await _supabase
          .from('leaderboard')
          .select()
          .order('completed_at', ascending: false)
          .limit(limit);

      return (response as List)
          .map((item) => LeaderboardEntry.fromJson(item))
          .toList();
    } catch (e) {
      debugPrint('❌ Error al obtener records recientes: $e');
      return [];
    }
  }

  /// Verificar si un tiempo es top 10 para un tamaño específico
  Future<bool> isTopTenTime(int timeSeconds, String puzzleSize) async {
    try {
      final topPlayers = await getTopPlayersBySize(puzzleSize, limit: 10);
      
      if (topPlayers.length < 10) return true;
      
      return timeSeconds < topPlayers.last.timeSeconds;
    } catch (e) {
      debugPrint('❌ Error al verificar top 10: $e');
      return false;
    }
  }

  /// Formato de tiempo MM:SS
  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}
