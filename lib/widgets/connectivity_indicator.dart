import 'package:flutter/material.dart';

/// Widget that shows connectivity status
/// Can be placed in AppBar or as a floating indicator
class ConnectivityIndicator extends StatelessWidget {
  final bool isOnline;
  final bool isSupabaseEnabled;

  const ConnectivityIndicator({
    super.key,
    required this.isOnline,
    required this.isSupabaseEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final icon = isOnline
        ? Icons.cloud_done_outlined
        : Icons.cloud_off_outlined;
    
    final color = isOnline
        ? Colors.green
        : Colors.orange;

    final tooltip = isOnline
        ? (isSupabaseEnabled 
            ? 'Online - Using Supabase' 
            : 'Online - Supabase not configured')
        : 'Offline - Using local words';

    return Tooltip(
      message: tooltip,
      child: Icon(
        icon,
        color: color,
        size: 20,
      ),
    );
  }
}

/// Provider for connectivity indicator (optional enhancement)
/// This can be added to providers.dart if needed
/// 
/// Example usage in AppBar:
/// ```dart
/// AppBar(
///   title: Text('Crossword Puzzle'),
///   actions: [
///     StreamBuilder<bool>(
///       stream: connectivityStream,
///       initialData: false,
///       builder: (context, snapshot) {
///         return ConnectivityIndicator(
///           isOnline: snapshot.data ?? false,
///           isSupabaseEnabled: SupabaseConfig.isConfigured,
///         );
///       },
///     ),
///     _CrosswordPuzzleAppMenu(),
///   ],
/// )
/// ```
