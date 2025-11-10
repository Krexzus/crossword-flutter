import wave
import struct
import math

def generate_background_music(filename, duration_seconds=30, sample_rate=44100):
    """
    Genera una melodía de fondo relajante con acordes suaves
    Duración: 30 segundos (se reproducirá en loop)
    """
    wav_file = wave.open(filename, 'w')
    wav_file.setnchannels(2)  # Stereo
    wav_file.setsampwidth(2)
    wav_file.setframerate(sample_rate)
    
    # Progresión de acordes relajante (frecuencias en Hz)
    # Usamos acordes mayores y menores para crear ambiente agradable
    chord_progression = [
        # Acorde 1: C mayor (Do-Mi-Sol)
        [(261.63, 329.63, 392.00), 4.0],
        # Acorde 2: G mayor (Sol-Si-Re)
        [(392.00, 493.88, 587.33), 4.0],
        # Acorde 3: Am (La-Do-Mi)
        [(220.00, 261.63, 329.63), 4.0],
        # Acorde 4: F mayor (Fa-La-Do)
        [(349.23, 440.00, 523.25), 4.0],
        # Acorde 5: C mayor (Do-Mi-Sol)
        [(261.63, 329.63, 392.00), 4.0],
        # Acorde 6: Em (Mi-Sol-Si)
        [(329.63, 392.00, 493.88), 4.0],
        # Acorde 7: Am (La-Do-Mi)
        [(220.00, 261.63, 329.63), 4.0],
        # Acorde 8: G mayor (Sol-Si-Re)
        [(392.00, 493.88, 587.33), 2.0],
    ]
    
    total_samples = int(sample_rate * duration_seconds)
    current_sample = 0
    
    for chord, duration in chord_progression:
        chord_samples = int(sample_rate * duration)
        
        for i in range(chord_samples):
            if current_sample >= total_samples:
                break
            
            # Calcular tiempo actual para envelope
            t = i / sample_rate
            
            # Envelope suave (fade in y fade out por acorde)
            envelope = 1.0
            fade_time = 0.2  # 200ms de fade
            if t < fade_time:
                envelope = t / fade_time
            elif t > duration - fade_time:
                envelope = (duration - t) / fade_time
            
            # Generar sonido del acorde (suma de 3 notas)
            left_sample = 0
            right_sample = 0
            
            for freq in chord:
                # Onda sinusoidal para cada nota del acorde
                phase = 2.0 * math.pi * freq * (current_sample / sample_rate)
                note_value = math.sin(phase)
                
                # Añadir un poco de reverb natural (delay suave)
                if current_sample > sample_rate * 0.05:  # 50ms delay
                    delay_phase = 2.0 * math.pi * freq * ((current_sample - sample_rate * 0.05) / sample_rate)
                    note_value += 0.3 * math.sin(delay_phase)
                
                # Volumen bajo para que no sea intrusivo (20% del máximo)
                note_value *= 0.2
                
                left_sample += note_value
                right_sample += note_value * 0.95  # Ligeramente diferente para estereo
            
            # Aplicar envelope
            left_sample *= envelope
            right_sample *= envelope
            
            # Normalizar y convertir a int16
            left_value = int(left_sample * 32767.0 / len(chord))
            right_value = int(right_sample * 32767.0 / len(chord))
            
            # Limitar valores
            left_value = max(-32767, min(32767, left_value))
            right_value = max(-32767, min(32767, right_value))
            
            # Escribir sample estéreo (L-R-L-R...)
            data = struct.pack('<hh', left_value, right_value)
            wav_file.writeframes(data)
            
            current_sample += 1
    
    wav_file.close()
    print(f"✓ Generated background music: {filename} ({duration_seconds}s)")

# Generar música de fondo
print("Generating background music...")
generate_background_music('assets/sounds/background_music.wav', duration_seconds=30)
print("Background music generated successfully!")
