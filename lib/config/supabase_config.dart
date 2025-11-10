/// Configuration file for Supabase
/// 
/// IMPORTANT: Replace these values with your actual Supabase credentials
/// 
/// To get your Supabase credentials:
/// 1. Go to https://supabase.com
/// 2. Create a project (or use existing one)
/// 3. Go to Project Settings > API
/// 4. Copy your Project URL and anon/public key
/// 5. Create a table named 'words' with the following structure:
///    - id: int8 (primary key, auto-increment)
///    - word: text (not null)
///    - created_at: timestamp (optional, default: now())
/// 6. Upload your words using the utility function in WordService
///
/// Example SQL to create the table:
/// ```sql
/// CREATE TABLE words (
///   id BIGSERIAL PRIMARY KEY,
///   word TEXT NOT NULL UNIQUE,
///   created_at TIMESTAMP DEFAULT NOW()
/// );
/// 
/// CREATE INDEX idx_words_word ON words(word);
/// ```

class SupabaseConfig {
  /// Your Supabase project URL
  /// Example: 'https://abcdefghijklmnop.supabase.co'
  static const String supabaseUrl = 'https://oybnwimzejtdgjwuddpk.supabase.co';

  /// Your Supabase anon/public key
  /// This key is safe to use in client-side code
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im95Ym53aW16ZWp0ZGdqd3VkZHBrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIxOTM3NzMsImV4cCI6MjA3Nzc2OTc3M30.K-0YDrO3gJOKRMLXfcL23Sft1ylyuIkWVtDXHI82d4Y';

  /// Table name for words in Supabase
  static const String wordsTableName = 'words';

  /// Check if Supabase is configured
  static bool get isConfigured =>
      supabaseUrl != 'YOUR_SUPABASE_URL' && 
      supabaseAnonKey != 'YOUR_SUPABASE_ANON_KEY';
}
