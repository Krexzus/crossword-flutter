import 'package:built_collection/built_collection.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'isolates.dart';
import 'model.dart' as model;
import 'services/word_service.dart';

part 'providers.g.dart';

const backgroundWorkerCount = 4;

/// A provider for the wordlist to use when generating the crossword.
/// This provider automatically:
/// 1. Checks internet connectivity
/// 2. Tries to load words from Supabase if online
/// 3. Falls back to local assets if offline or Supabase fails
@riverpod
Future<BuiltSet<String>> wordList(WordListRef ref) async {
  final wordService = WordService();
  try {
    return await wordService.loadWords();
  } finally {
    wordService.dispose();
  }
}

/// An enumeration for different sizes of [model.Crossword]s.
enum CrosswordSize {
  small(width: 20, height: 11),
  medium(width: 40, height: 22),
  large(width: 80, height: 44),
  xlarge(width: 160, height: 88),
  xxlarge(width: 500, height: 500);

  const CrosswordSize({required this.width, required this.height});

  final int width;
  final int height;
  String get label => '$width x $height';
}

/// A provider that holds the current size of the crossword to generate.
@Riverpod(keepAlive: true)
class Size extends _$Size {
  var _size = CrosswordSize.medium;

  @override
  CrosswordSize build() => _size;

  void setSize(CrosswordSize size) {
    _size = size;
    ref.invalidateSelf();
  }
}

@riverpod
Stream<model.WorkQueue> workQueue(Ref ref) async* {
  final size = ref.watch(sizeProvider);
  final wordListAsync = ref.watch(wordListProvider);
  final emptyCrossword = model.Crossword.crossword(
    width: size.width,
    height: size.height,
  );
  final emptyWorkQueue = model.WorkQueue.from(
    crossword: emptyCrossword,
    candidateWords: BuiltSet<String>(),
    startLocation: model.Location.at(0, 0),
  );

  yield* wordListAsync.when(
    data: (wordList) {
      // Seleccionar una letra aleatoria del abecedario
      final letters = 'abcdefghijklmnopqrstuvwxyz'.split('').toList();
      letters.shuffle();
      
      // Buscar palabras que empiecen con letras diferentes hasta encontrar suficientes
      BuiltSet<String> filteredWords = BuiltSet<String>();
      String? selectedLetter;
      for (final letter in letters) {
        filteredWords = wordList.where((word) => 
          word.isNotEmpty && word[0].toLowerCase() == letter
        ).toBuiltSet();
        
        // Si encontramos al menos 50 palabras con esta letra, usarlas
        if (filteredWords.length >= 50) {
          selectedLetter = letter.toUpperCase();
          debugPrint('🎲 Generating crossword with words starting with "$selectedLetter" (${filteredWords.length} words available)');
          // Guardar la letra seleccionada en el provider
          ref.read(startingLetterProvider.notifier).setLetter(selectedLetter);
          break;
        }
      }
      
      // Si no encontramos suficientes palabras con una letra, usar todas
      if (filteredWords.length < 50) {
        debugPrint('⚠️ Not enough words for single letter, using all ${wordList.length} words');
        filteredWords = wordList;
        ref.read(startingLetterProvider.notifier).setLetter(null);
      }
      
      return exploreCrosswordSolutions(
        crossword: emptyCrossword,
        wordList: filteredWords,
        maxWorkerCount: backgroundWorkerCount,
      );
    },
    error: (error, stackTrace) async* {
      debugPrint('Error loading word list: $error');
      yield emptyWorkQueue;
    },
    loading: () async* {
      yield emptyWorkQueue;
    },
  );
}

@riverpod
class Puzzle extends _$Puzzle {
  model.CrosswordPuzzleGame _puzzle = model.CrosswordPuzzleGame.from(
    crossword: model.Crossword.crossword(width: 0, height: 0),
    candidateWords: BuiltSet<String>(),
  );

  @override
  model.CrosswordPuzzleGame build() {
    final size = ref.watch(sizeProvider);
    final wordList = ref.watch(wordListProvider).value;
    final workQueue = ref.watch(workQueueProvider).value;

    if (wordList != null &&
        workQueue != null &&
        workQueue.isCompleted &&
        (_puzzle.crossword.height != size.height ||
            _puzzle.crossword.width != size.width ||
            _puzzle.crossword != workQueue.crossword)) {
      compute(_puzzleFromCrosswordTrampoline, (
        workQueue.crossword,
        wordList,
      )).then((puzzle) {
        _puzzle = puzzle;
        ref.invalidateSelf();
      });
    }

    return _puzzle;
  }

  Future<void> selectWord({
    required model.Location location,
    required String word,
    required model.Direction direction,
  }) async {
    final candidate = await compute(_puzzleSelectWordTrampoline, (
      _puzzle,
      location,
      word,
      direction,
    ));

    if (candidate != null) {
      _puzzle = candidate;
      ref.invalidateSelf();
    } else {
      debugPrint('Invalid word selection: $word');
    }
  }

  bool canSelectWord({
    required model.Location location,
    required String word,
    required model.Direction direction,
  }) {
    return _puzzle.canSelectWord(
      location: location,
      word: word,
      direction: direction,
    );
  }
}

/// Provider para almacenar la letra con la que empiezan las palabras del crucigrama actual
@Riverpod(keepAlive: true)
class StartingLetter extends _$StartingLetter {
  String? _letter;

  @override
  String? build() => _letter;

  void setLetter(String? letter) {
    _letter = letter;
    ref.invalidateSelf();
  }
}

/// Provider para el cronómetro del juego
@Riverpod(keepAlive: true)
class GameTimer extends _$GameTimer {
  int _elapsedSeconds = 0;
  DateTime? _startTime;

  @override
  int build() => _elapsedSeconds;

  void start() {
    _startTime = DateTime.now();
    _elapsedSeconds = 0;
    ref.invalidateSelf();
  }

  void update() {
    if (_startTime != null) {
      _elapsedSeconds = DateTime.now().difference(_startTime!).inSeconds;
      ref.invalidateSelf();
    }
  }

  void reset() {
    _startTime = null;
    _elapsedSeconds = 0;
    ref.invalidateSelf();
  }

  int get elapsed => _elapsedSeconds;
}

// Trampoline functions to disentangle these Isolate target calls from the
// unsendable reference to the [Puzzle] provider.

Future<model.CrosswordPuzzleGame> _puzzleFromCrosswordTrampoline(
  (model.Crossword, BuiltSet<String>) args,
) async =>
    model.CrosswordPuzzleGame.from(crossword: args.$1, candidateWords: args.$2);

model.CrosswordPuzzleGame? _puzzleSelectWordTrampoline(
  (model.CrosswordPuzzleGame, model.Location, String, model.Direction) args,
) => args.$1.selectWord(location: args.$2, word: args.$3, direction: args.$4);
