import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import '../services/audio_service.dart';
import 'crossword_generator_widget.dart';
import 'crossword_puzzle_widget.dart';
import 'puzzle_completed_widget.dart';

class CrosswordPuzzleApp extends StatelessWidget {
  const CrosswordPuzzleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return _EagerInitialization(
      child: Scaffold(
        appBar: AppBar(
          actions: [_CrosswordPuzzleAppMenu()],
          titleTextStyle: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          title: Text('Crossword Puzzle'),
        ),
        body: SafeArea(
          child: Consumer(
            builder: (context, ref, _) {
              final workQueueAsync = ref.watch(workQueueProvider);
              final puzzleSolved = ref.watch(
                puzzleProvider.select((puzzle) => puzzle.solved),
              );
              final elapsedSeconds = ref.watch(gameTimerProvider);
              final startingLetter = ref.watch(startingLetterProvider);

              return workQueueAsync.when(
                data: (workQueue) {
                  if (puzzleSolved) {
                    // Detener el cronómetro cuando se complete
                    return PuzzleCompletedWidget(
                      elapsedSeconds: elapsedSeconds,
                      startingLetter: startingLetter,
                    );
                  }
                  if (workQueue.isCompleted &&
                      workQueue.crossword.characters.isNotEmpty) {
                    return _GameWithTimer();
                  }
                  return CrosswordGeneratorWidget();
                },
                loading: () => Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(child: Text('$error')),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GameWithTimer extends ConsumerStatefulWidget {
  const _GameWithTimer();

  @override
  ConsumerState<_GameWithTimer> createState() => _GameWithTimerState();
}

class _GameWithTimerState extends ConsumerState<_GameWithTimer> {
  @override
  void initState() {
    super.initState();
    // Iniciar el cronómetro cuando el juego está listo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(gameTimerProvider.notifier).start();
      _startTimer();
    });
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        final puzzleSolved = ref.read(
          puzzleProvider.select((puzzle) => puzzle.solved),
        );
        
        if (!puzzleSolved) {
          ref.read(gameTimerProvider.notifier).update();
          _startTimer();
        }
      }
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final elapsedSeconds = ref.watch(gameTimerProvider);
    final startingLetter = ref.watch(startingLetterProvider);

    return Column(
      children: [
        // Barra de información superior
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Letra inicial
              if (startingLetter != null)
                Row(
                  children: [
                    Icon(Icons.abc,
                        color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 4),
                    Text(
                      'Letra: $startingLetter',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              // Cronómetro
              Row(
                children: [
                  Icon(Icons.timer,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 4),
                  Text(
                    _formatTime(elapsedSeconds),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Widget del crucigrama
        Expanded(
          child: CrosswordPuzzleWidget(),
        ),
      ],
    );
  }
}

class _EagerInitialization extends ConsumerWidget {
  const _EagerInitialization({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(wordListProvider);
    return child;
  }
}

class _CrosswordPuzzleAppMenu extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => _SettingsMenu();
}

class _SettingsMenu extends ConsumerStatefulWidget {
  @override
  ConsumerState<_SettingsMenu> createState() => _SettingsMenuState();
}

class _SettingsMenuState extends ConsumerState<_SettingsMenu> {
  final _audioService = AudioService();
  bool _soundEnabled = true;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      menuChildren: [
        // Opciones de tamaño
        for (final entry in CrosswordSize.values)
          MenuItemButton(
            onPressed: () => ref.read(sizeProvider.notifier).setSize(entry),
            leadingIcon: entry == ref.watch(sizeProvider)
                ? Icon(Icons.radio_button_checked_outlined)
                : Icon(Icons.radio_button_unchecked_outlined),
            child: Text(entry.label),
          ),
        Divider(),
        // Control de sonido/vibración
        MenuItemButton(
          onPressed: () {
            setState(() {
              _soundEnabled = !_soundEnabled;
              _audioService.soundEnabled = _soundEnabled;
            });
            // Reproducir feedback cuando se activa
            if (_soundEnabled) {
              _audioService.playSelectSound();
            }
          },
          leadingIcon: Icon(
            _soundEnabled ? Icons.vibration : Icons.mobile_off,
          ),
          child: Text(_soundEnabled ? 'Vibración: ON' : 'Vibración: OFF'),
        ),
      ],
      builder: (context, controller, child) => IconButton(
        onPressed: () => controller.open(),
        icon: Icon(Icons.settings),
      ),
    );
  }
}

