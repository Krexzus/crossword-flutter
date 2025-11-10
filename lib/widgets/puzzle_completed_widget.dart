import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/audio_service.dart';
import '../services/leaderboard_service.dart';
import '../providers.dart';

class PuzzleCompletedWidget extends ConsumerStatefulWidget {
  final int elapsedSeconds;
  final String? startingLetter;

  const PuzzleCompletedWidget({
    super.key,
    required this.elapsedSeconds,
    this.startingLetter,
  });

  @override
  ConsumerState<PuzzleCompletedWidget> createState() =>
      _PuzzleCompletedWidgetState();
}

class _PuzzleCompletedWidgetState extends ConsumerState<PuzzleCompletedWidget> {
  final _audioService = AudioService();
  final _leaderboardService = LeaderboardService();
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    // Reproducir sonido de victoria cuando se muestra este widget
    Future.microtask(() => _audioService.playVictorySound());
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final size = ref.read(sizeProvider);
    final puzzle = ref.read(puzzleProvider);

    final success = await _leaderboardService.saveRecord(
      playerName: _nameController.text.trim(),
      timeSeconds: widget.elapsedSeconds,
      puzzleSize: size.label,
      puzzleWidth: size.width,
      puzzleHeight: size.height,
      totalWords: puzzle.crossword.words.length,
      startingLetter: widget.startingLetter,
    );

    setState(() {
      _isSaving = false;
      _isSaved = success;
    });

    if (success) {
      // Esperar 1 segundo antes de regresar
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        // Reiniciar completamente el juego
        _restartGame();
      }
    }
  }

  void _restartGame() {
    // Reiniciar el cronómetro
    ref.read(gameTimerProvider.notifier).reset();
    
    // Invalidar todos los providers para forzar regeneración
    ref.invalidate(workQueueProvider);
    ref.invalidate(puzzleProvider);
    ref.invalidate(wordListProvider);
    
    // Navegar de vuelta reemplazando la ruta actual
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          elevation: 8,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.celebration,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  '¡Puzzle Completado!',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  '🎉 ¡Felicidades! 🎉',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 24),
                
                // Mostrar tiempo
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Tu Tiempo',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatTime(widget.elapsedSeconds),
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),

                if (!_isSaved) ...[
                  Text(
                    'Guarda tu record',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  
                  // Formulario
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Tu nombre',
                            hintText: 'Ingresa tu nombre',
                            prefixIcon: const Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          textCapitalization: TextCapitalization.words,
                          maxLength: 20,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Por favor ingresa tu nombre';
                            }
                            if (value.trim().length < 2) {
                              return 'El nombre debe tener al menos 2 letras';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        // Botones
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _isSaving ? null : _restartGame,
                                child: const Text('Saltar'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 2,
                              child: FilledButton(
                                onPressed: _isSaving ? null : _saveRecord,
                                child: _isSaving
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Guardar Record'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // Mensaje de éxito
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 48,
                          color: Colors.green,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '¡Record guardado!',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Regresando al juego...',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
