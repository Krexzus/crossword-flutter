import 'dart:convert';
import 'package:built_collection/built_collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'connectivity_service.dart';
import 'supabase_service.dart';

/// Service that manages word loading with fallback strategy:
/// 1. Check internet connection
/// 2. If online: try to load from Supabase
/// 3. If offline or Supabase fails: load from local assets
class WordService {
  final ConnectivityService _connectivityService = ConnectivityService();
  final SupabaseService _supabaseService = SupabaseService();
  
  static const String _localWordsPath = 'assets/words.txt';

  /// Load words with intelligent fallback strategy
  Future<BuiltSet<String>> loadWords() async {
    debugPrint('🔍 Starting word loading process...');
    
    // Step 1: Check internet connectivity
    final hasInternet = await _connectivityService.hasInternetConnection();
    
    if (!hasInternet) {
      debugPrint('📱 No internet connection, loading from local assets');
      return await _loadLocalWords();
    }

    // Step 2: Try to load from Supabase
    try {
      debugPrint('☁️ Internet available, attempting to load from Supabase...');
      
      // Test Supabase connection first
      final isSupabaseWorking = await _supabaseService.testConnection();
      
      if (!isSupabaseWorking) {
        debugPrint('⚠️ Supabase not configured or not working, using local words');
        return await _loadLocalWords();
      }

      final wordsFromSupabase = await _supabaseService.fetchWords();
      
      if (wordsFromSupabase.isEmpty) {
        debugPrint('⚠️ No words in Supabase, falling back to local');
        return await _loadLocalWords();
      }

      // Process Supabase words with the same filtering logic
      final processedWords = _processWords(wordsFromSupabase);
      debugPrint('✅ Successfully loaded ${processedWords.length} words from Supabase');
      return processedWords;
      
    } catch (e) {
      debugPrint('❌ Error loading from Supabase: $e');
      debugPrint('📱 Falling back to local words');
      return await _loadLocalWords();
    }
  }

  /// Load words from local assets
  Future<BuiltSet<String>> _loadLocalWords() async {
    try {
      debugPrint('📂 Loading words from local assets: $_localWordsPath');
      
      final wordsString = await rootBundle.loadString(_localWordsPath);
      final wordsList = const LineSplitter().convert(wordsString);
      
      // Shuffle the word list to ensure random distribution
      wordsList.shuffle();
      
      final processedWords = _processWords(wordsList);
      debugPrint('✅ Successfully loaded ${processedWords.length} words from local assets (shuffled)');
      return processedWords;
      
    } catch (e) {
      debugPrint('❌ Error loading local words: $e');
      rethrow;
    }
  }

  /// Process and filter words according to crossword requirements
  BuiltSet<String> _processWords(List<String> words) {
    // This codebase requires that all words consist of lowercase characters
    // in the range 'a'-'z'. Words containing uppercase letters will be
    // lowercased, and words containing runes outside this range will
    // be removed.
    final re = RegExp(r'^[a-z]+$');
    
    return words.toBuiltSet().rebuild(
      (b) => b
        ..map((word) => word.toLowerCase().trim())
        ..where((word) => word.length > 2)
        ..where((word) => re.hasMatch(word)),
    );
  }

  /// Upload local words to Supabase (utility function)
  /// Call this once to populate your Supabase database
  Future<void> uploadLocalWordsToSupabase() async {
    try {
      debugPrint('📤 Starting upload of local words to Supabase...');
      
      // Load local words
      final wordsString = await rootBundle.loadString(_localWordsPath);
      final wordsList = const LineSplitter().convert(wordsString);
      
      // Process them
      final processedWords = _processWords(wordsList);
      
      // Upload to Supabase
      await _supabaseService.uploadWords(processedWords.toList());
      
      debugPrint('✅ Successfully uploaded ${processedWords.length} words to Supabase');
    } catch (e) {
      debugPrint('❌ Error uploading words to Supabase: $e');
      rethrow;
    }
  }

  /// Get connectivity stream
  Stream<bool> get connectivityStream => _connectivityService.connectivityStream;

  void dispose() {
    _connectivityService.dispose();
  }
}
