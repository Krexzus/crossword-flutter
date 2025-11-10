"""
Script para generar archivos de audio MP3 para el juego de crucigramas.
Genera tonos simples usando numpy y scipy.

Requiere: pip install numpy scipy
"""

import numpy as np
from scipy.io import wavfile
import os

def generate_tone(frequency, duration, filename, sample_rate=44100):
    """Genera un tono simple y lo guarda como WAV"""
    # Generar el tiempo
    t = np.linspace(0, duration, int(sample_rate * duration))
    
    # Generar el tono con envolvente para evitar clics
    envelope = np.ones_like(t)
    fade_samples = int(0.01 * sample_rate)  # 10ms fade
    envelope[:fade_samples] = np.linspace(0, 1, fade_samples)
    envelope[-fade_samples:] = np.linspace(1, 0, fade_samples)
    
    audio = np.sin(2 * np.pi * frequency * t) * envelope
    audio = (audio * 32767).astype(np.int16)
    
    # Guardar como WAV
    wavfile.write(filename, sample_rate, audio)
    print(f"✅ Generado: {filename}")

if __name__ == "__main__":
    # Crear la carpeta si no existe
    output_dir = "."
    
    # Generar sonidos
    print("🎵 Generando archivos de audio...")
    
    # Sonido de selección: tono corto y agudo
    generate_tone(800, 0.15, os.path.join(output_dir, "select.wav"))
    
    # Sonido de error: tono bajo
    generate_tone(200, 0.25, os.path.join(output_dir, "error.wav"))
    
    # Sonido de victoria: tono ascendente (simplificado a un tono alto)
    generate_tone(1200, 0.5, os.path.join(output_dir, "victory.wav"))
    
    # Sonido de generación: tono muy corto
    generate_tone(600, 0.1, os.path.join(output_dir, "generating.wav"))
    
    print("\n✅ Todos los archivos WAV generados!")
    print("\nAhora necesitas convertir los archivos WAV a MP3.")
    print("Usa un conversor online como: https://online-audio-converter.com/")
    print("O instala ffmpeg y ejecuta:")
    print("  ffmpeg -i select.wav select.mp3")
    print("  ffmpeg -i error.wav error.mp3")
    print("  ffmpeg -i victory.wav victory.mp3")
    print("  ffmpeg -i generating.wav generating.mp3")
