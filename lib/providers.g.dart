// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$wordListHash() => r'8c635d7aedd49af290ca9a14ecb95b56b7f9090a';

/// A provider for the wordlist to use when generating the crossword.
/// This provider automatically:
/// 1. Checks internet connectivity
/// 2. Tries to load words from Supabase if online
/// 3. Falls back to local assets if offline or Supabase fails
///
/// Copied from [wordList].
@ProviderFor(wordList)
final wordListProvider = AutoDisposeFutureProvider<BuiltSet<String>>.internal(
  wordList,
  name: r'wordListProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$wordListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WordListRef = AutoDisposeFutureProviderRef<BuiltSet<String>>;
String _$workQueueHash() => r'a933a5b14be2e5bb84cfd94cae5ae5363748697e';

/// See also [workQueue].
@ProviderFor(workQueue)
final workQueueProvider = AutoDisposeStreamProvider<model.WorkQueue>.internal(
  workQueue,
  name: r'workQueueProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$workQueueHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WorkQueueRef = AutoDisposeStreamProviderRef<model.WorkQueue>;
String _$sizeHash() => r'e551985965bf4119e8d90c0e8aa4f4d68a555b73';

/// A provider that holds the current size of the crossword to generate.
///
/// Copied from [Size].
@ProviderFor(Size)
final sizeProvider = NotifierProvider<Size, CrosswordSize>.internal(
  Size.new,
  name: r'sizeProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$sizeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$Size = Notifier<CrosswordSize>;
String _$puzzleHash() => r'dddad218b4318b008af2db67dd0ff284bcef3231';

/// See also [Puzzle].
@ProviderFor(Puzzle)
final puzzleProvider =
    AutoDisposeNotifierProvider<Puzzle, model.CrosswordPuzzleGame>.internal(
      Puzzle.new,
      name: r'puzzleProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$puzzleHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$Puzzle = AutoDisposeNotifier<model.CrosswordPuzzleGame>;
String _$startingLetterHash() => r'1ba75625b363b134f01ea01b0d8d7841ab3eadc4';

/// Provider para almacenar la letra con la que empiezan las palabras del crucigrama actual
///
/// Copied from [StartingLetter].
@ProviderFor(StartingLetter)
final startingLetterProvider =
    NotifierProvider<StartingLetter, String?>.internal(
      StartingLetter.new,
      name: r'startingLetterProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$startingLetterHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$StartingLetter = Notifier<String?>;
String _$gameTimerHash() => r'b6fb6a5cadcdcfaee55ada98fc41e3a09010cd07';

/// Provider para el cronómetro del juego
///
/// Copied from [GameTimer].
@ProviderFor(GameTimer)
final gameTimerProvider = NotifierProvider<GameTimer, int>.internal(
  GameTimer.new,
  name: r'gameTimerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$gameTimerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$GameTimer = Notifier<int>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
