# 🎵 Archivos de Audio para el Juego

Esta carpeta debe contener los siguientes archivos de audio:

- `select.mp3` - Sonido al seleccionar una palabra correcta
- `error.mp3` - Sonido al seleccionar una palabra incorrecta  
- `victory.mp3` - Sonido al completar el crucigrama
- `generating.mp3` - Sonido durante la generación del crucigrama

## 📥 Cómo obtener los archivos

### Opción más fácil: Descargar desde Zapsplat (gratis, sin registro)

1. Ve a https://www.zapsplat.com/sound-effect-categories/
2. Busca y descarga:
   - "UI Click" o "Button Click" → renombrar a `select.mp3`
   - "Error Beep" o "Wrong Buzz" → renombrar a `error.mp3`
   - "Success Chime" o "Level Complete" → renombrar a `victory.mp3`
   - "Whoosh Short" → renombrar a `generating.mp3`

### Alternativa: Mixkit (sin registro)

1. Ve a https://mixkit.co/free-sound-effects/
2. Busca sonidos de UI/Game
3. Descarga y renombra los archivos

### Placeholder temporal

Si necesitas probar la app inmediatamente, puedes:
1. Descargar CUALQUIER archivo MP3 corto
2. Copiarlo 4 veces con los nombres requeridos
3. Reemplazarlos después con sonidos mejores

## ✅ Verificar instalación

Una vez que tengas los 4 archivos, ejecuta:
```
flutter pub get
flutter run
```
