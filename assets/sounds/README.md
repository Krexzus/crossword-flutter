# Generador de Sonidos para el Juego

## 🔊 Sonidos Necesarios

Este juego necesita 4 archivos de sonido:

1. **select.mp3** - Sonido de selección (440 Hz, 0.1s)
2. **error.mp3** - Sonido de error (200 Hz, 0.2s)
3. **victory.mp3** - Sonido de victoria (secuencia ascendente)
4. **generating.mp3** - Sonido de generación (tono suave)

## 📝 Opciones para Obtener los Sonidos

### Opción 1: Usar Sitios Web de Sonidos Gratuitos

Descarga sonidos gratuitos de:
- **Freesound.org** - https://freesound.org/
- **Zapsplat.com** - https://www.zapsplat.com/
- **Mixkit.co** - https://mixkit.co/free-sound-effects/

Busca:
- "UI click" para select.mp3
- "error beep" para error.mp3
- "success" o "win" para victory.mp3
- "notification" para generating.mp3

### Opción 2: Generar con Python (Recomendado)

Si tienes Python instalado, ejecuta este script:

```python
# save_sounds.py
import math
import wave
import struct

def generate_tone(frequency, duration, filename):
    sample_rate = 44100
    num_samples = int(sample_rate * duration)
    
    with wave.open(filename, 'w') as wav_file:
        wav_file.setnchannels(1)
        wav_file.setsampwidth(2)
        wav_file.setframerate(sample_rate)
        
        for i in range(num_samples):
            value = int(32767 * 0.3 * math.sin(2 * math.pi * frequency * i / sample_rate))
            wav_file.writeframes(struct.pack('h', value))

# Generar sonidos
generate_tone(800, 0.1, 'select.wav')  # Click agudo corto
generate_tone(200, 0.2, 'error.wav')   # Beep grave
generate_tone(1000, 0.5, 'victory.wav') # Tono de victoria
generate_tone(600, 0.15, 'generating.wav') # Notificación suave

print("✅ Sonidos generados!")
print("Convierte los .wav a .mp3 con: ffmpeg -i input.wav output.mp3")
```

Luego convierte los WAV a MP3 con FFmpeg:
```bash
ffmpeg -i select.wav -codec:a libmp3lame -b:a 128k select.mp3
ffmpeg -i error.wav -codec:a libmp3lame -b:a 128k error.mp3
ffmpeg -i victory.wav -codec:a libmp3lame -b:a 128k victory.mp3
ffmpeg -i generating.wav -codec:a libmp3lame -b:a 128k generating.mp3
```

### Opción 3: Usar Online Tone Generator

Ve a https://onlinetonegenerator.com/ y crea:
1. **Select**: 800 Hz, 0.1 segundos
2. **Error**: 200 Hz, 0.2 segundos
3. **Victory**: 1000 Hz, 0.5 segundos
4. **Generating**: 600 Hz, 0.15 segundos

Descarga como MP3 y guárdalos en `assets/sounds/`

### Opción 4: Usar Archivos Temporales (Para Testing)

Por ahora, puedes copiar el mismo archivo 4 veces con diferentes nombres.
La app funcionará sin errores aunque los sonidos sean iguales.

## 📂 Estructura Final

```
assets/
  sounds/
    select.mp3      (sonido corto y agudo)
    error.mp3       (sonido grave más largo)
    victory.mp3     (sonido de éxito)
    generating.mp3  (sonido suave)
```

## 🚀 Una Vez que Tengas los Archivos

1. Coloca los archivos MP3 en `assets/sounds/`
2. La app los detectará automáticamente
3. ¡Disfruta del juego con sonido!

## ⚠️ Nota Importante

Si no tienes los archivos de sonido todavía, la app funcionará sin problemas.
Solo verás advertencias en la consola pero el juego seguirá funcionando.
