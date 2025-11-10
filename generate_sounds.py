import wave
import struct
import math

def generate_beep(filename, frequency, duration_ms, sample_rate=44100):
    """Generate a simple beep sound"""
    duration_seconds = duration_ms / 1000.0
    num_samples = int(sample_rate * duration_seconds)
    
    # Open wave file
    wav_file = wave.open(filename, 'w')
    wav_file.setnchannels(1)  # Mono
    wav_file.setsampwidth(2)  # 2 bytes per sample
    wav_file.setframerate(sample_rate)
    
    # Generate sine wave
    for i in range(num_samples):
        # Sine wave formula
        value = int(32767.0 * math.sin(2.0 * math.pi * frequency * i / sample_rate))
        # Apply envelope (fade in/out) to avoid clicks
        if i < sample_rate * 0.01:  # Fade in (10ms)
            value = int(value * (i / (sample_rate * 0.01)))
        elif i > num_samples - sample_rate * 0.01:  # Fade out (10ms)
            value = int(value * ((num_samples - i) / (sample_rate * 0.01)))
        
        data = struct.pack('<h', value)
        wav_file.writeframes(data)
    
    wav_file.close()
    print(f"Generated: {filename}")

def generate_victory_pattern(filename, sample_rate=44100):
    """Generate a victory pattern: beep-pause-beep-pause-longer beep"""
    # Pattern: 100ms @ 800Hz, 50ms pause, 100ms @ 1000Hz, 50ms pause, 300ms @ 1200Hz
    beeps = [
        (800, 100),   # First beep
        (0, 50),      # Pause
        (1000, 100),  # Second beep
        (0, 50),      # Pause
        (1200, 300),  # Victory beep
    ]
    
    wav_file = wave.open(filename, 'w')
    wav_file.setnchannels(1)
    wav_file.setsampwidth(2)
    wav_file.setframerate(sample_rate)
    
    for frequency, duration_ms in beeps:
        duration_seconds = duration_ms / 1000.0
        num_samples = int(sample_rate * duration_seconds)
        
        for i in range(num_samples):
            if frequency == 0:  # Pause (silence)
                value = 0
            else:
                value = int(32767.0 * 0.5 * math.sin(2.0 * math.pi * frequency * i / sample_rate))
                # Apply envelope
                if i < sample_rate * 0.01:
                    value = int(value * (i / (sample_rate * 0.01)))
                elif i > num_samples - sample_rate * 0.01:
                    value = int(value * ((num_samples - i) / (sample_rate * 0.01)))
            
            data = struct.pack('<h', value)
            wav_file.writeframes(data)
    
    wav_file.close()
    print(f"Generated: {filename}")

# Generate all sound files
print("Generating sound files...")
generate_beep('assets/sounds/select.wav', 1000, 50)      # 1000Hz, 50ms - Pleasant click
generate_beep('assets/sounds/error.wav', 400, 100)       # 400Hz, 100ms - Lower error tone
generate_beep('assets/sounds/generating.wav', 800, 30)   # 800Hz, 30ms - Quick tick
generate_victory_pattern('assets/sounds/victory.wav')    # Victory melody
print("All sound files generated successfully!")
