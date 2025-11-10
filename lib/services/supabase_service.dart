import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

/// Service to interact with Supabase for word storage
class SupabaseService {
  static const String _tableName = SupabaseConfig.wordsTableName;
  
  /// Initialize Supabase client
  static Future<void> initialize() async {
    // Don't initialize if not configured
    if (!SupabaseConfig.isConfigured) {
      debugPrint('⚠️ Supabase not configured, skipping initialization');
      return;
    }

    try {
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        anonKey: SupabaseConfig.supabaseAnonKey,
      );
      debugPrint('✅ Supabase initialized successfully');
    } catch (e) {
      debugPrint('❌ Error initializing Supabase: $e');
      rethrow;
    }
  }

  /// Get Supabase client instance
  SupabaseClient get _client => Supabase.instance.client;

  /// Fetch words from Supabase
  /// Expected table structure:
  /// - id: int (primary key)
  /// - word: text (the word itself)
  /// - created_at: timestamp (optional)
  Future<List<String>> fetchWords() async {
    try {
      debugPrint('📥 Fetching words from Supabase...');
      
      // Fetch words with random ordering from database
      // This ensures we get a diverse mix of words starting with different letters
      final response = await _client
          .from(_tableName)
          .select('word')
          .order('word', ascending: true); // We keep this for consistent queries
      
      if (response.isEmpty) {
        debugPrint('⚠️ No words found in Supabase');
        return [];
      }

      final words = (response as List)
          .map((item) => item['word'] as String)
          .toList();
      
      // Shuffle the words to ensure random distribution
      words.shuffle();
      
      debugPrint('✅ Successfully fetched ${words.length} words from Supabase (shuffled)');
      return words;
    } catch (e) {
      debugPrint('❌ Error fetching words from Supabase: $e');
      rethrow;
    }
  }

  /// Upload words to Supabase (utility function)
  /// Useful for initial data population
  Future<void> uploadWords(List<String> words) async {
    try {
      debugPrint('📤 Uploading ${words.length} words to Supabase...');
      
      // Convert words to format expected by Supabase
      final data = words.map((word) => {'word': word}).toList();
      
      // Insert in batches to avoid timeouts
      const batchSize = 1000;
      for (var i = 0; i < data.length; i += batchSize) {
        final end = (i + batchSize < data.length) ? i + batchSize : data.length;
        final batch = data.sublist(i, end);
        
        await _client.from(_tableName).insert(batch);
        debugPrint('  Uploaded batch ${i ~/ batchSize + 1}/${(data.length / batchSize).ceil()}');
      }
      
      debugPrint('✅ Successfully uploaded all words to Supabase');
    } catch (e) {
      debugPrint('❌ Error uploading words to Supabase: $e');
      rethrow;
    }
  }

  /// Check if Supabase connection is working
  Future<bool> testConnection() async {
    // Return false if not configured
    if (!SupabaseConfig.isConfigured) {
      return false;
    }

    try {
      await _client.from(_tableName).select('word').limit(1);
      return true;
    } catch (e) {
      debugPrint('❌ Supabase connection test failed: $e');
      return false;
    }
  }
}
