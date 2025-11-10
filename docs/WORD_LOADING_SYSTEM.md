# Sistema de Carga de Palabras con Fallback

Este proyecto implementa un sistema inteligente de carga de palabras que automáticamente:

1. **Verifica la conexión a internet**
2. **Carga desde Supabase** si hay internet y está configurado
3. **Usa palabras locales** como fallback si no hay internet o falla Supabase

## 🏗️ Arquitectura

### Servicios

- **`ConnectivityService`**: Verifica la conexión a internet usando `connectivity_plus`
- **`SupabaseService`**: Maneja la conexión y operaciones con Supabase
- **`WordService`**: Orquesta la lógica de carga con fallback automático

### Flujo de Carga

```mermaid
graph TD
    A[Inicio] --> B{¿Hay Internet?}
    B -->|No| C[Cargar desde Assets Local]
    B -->|Sí| D{¿Supabase Configurado?}
    D -->|No| C
    D -->|Sí| E{¿Supabase Funciona?}
    E -->|No| C
    E -->|Sí| F[Cargar desde Supabase]
    F -->|Error| C
    F -->|Éxito| G[Usar Palabras de Supabase]
    C --> H[Usar Palabras Locales]
```

## 🔧 Configuración de Supabase

### Paso 1: Crear Proyecto en Supabase

1. Ve a [https://supabase.com](https://supabase.com)
2. Crea una cuenta o inicia sesión
3. Crea un nuevo proyecto

### Paso 2: Crear la Tabla

Ejecuta este SQL en el editor de Supabase:

```sql
CREATE TABLE words (
  id BIGSERIAL PRIMARY KEY,
  word TEXT NOT NULL UNIQUE,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_words_word ON words(word);
```

### Paso 3: Obtener Credenciales

1. Ve a **Project Settings** > **API**
2. Copia:
   - **Project URL** (algo como: `https://abcdefghijklmnop.supabase.co`)
   - **anon/public key** (clave pública segura para usar en el cliente)

### Paso 4: Configurar la App

Edita `lib/config/supabase_config.dart`:

```dart
class SupabaseConfig {
  static const String supabaseUrl = 'https://TU-PROYECTO.supabase.co';
  static const String supabaseAnonKey = 'TU_ANON_KEY_AQUI';
  static const String wordsTableName = 'words';
  
  // ... resto del código
}
```

### Paso 5: Subir Palabras a Supabase (Opcional)

Si quieres usar Supabase como fuente de palabras, puedes subir el archivo local:

```dart
// Esto es una función de utilidad, puedes llamarla una vez para poblar tu BD
final wordService = WordService();
await wordService.uploadLocalWordsToSupabase();
```

## 📱 Modo Offline

La aplicación funciona perfectamente **sin configurar Supabase**:

- Detecta automáticamente si no hay configuración
- Usa las palabras del archivo `assets/words.txt`
- No muestra errores si Supabase no está disponible

## 🔍 Logs de Depuración

La aplicación muestra logs útiles para entender qué está pasando:

```
🔍 Starting word loading process...
🟢 Internet connection detected: [ConnectivityResult.wifi]
☁️ Internet available, attempting to load from Supabase...
⚠️ Supabase not configured or not working, using local words
📂 Loading words from local assets: assets/words.txt
✅ Successfully loaded 267750 words from local assets
```

### Emojis Usados

- 🔍 Inicio de proceso
- 🟢 Conexión disponible
- 🔴 Sin conexión
- ☁️ Intentando Supabase
- ⚠️ Advertencia/Fallback
- ❌ Error
- ✅ Éxito
- 📂 Carga local
- 📥 Descarga desde Supabase
- 📤 Subida a Supabase

## 🧪 Testing

### Probar Sin Internet

1. Desactiva WiFi y datos móviles
2. Ejecuta la app
3. Deberías ver: `🔴 No internet connection detected`
4. La app cargará palabras locales automáticamente

### Probar Con Internet (Sin Supabase)

1. Conecta a internet
2. **No configures** las credenciales de Supabase (déjalas como `'YOUR_SUPABASE_URL'`)
3. Ejecuta la app
4. Deberías ver: `⚠️ Supabase not configured or not working, using local words`

### Probar Con Supabase

1. Configura las credenciales en `supabase_config.dart`
2. Sube palabras a Supabase (usando `uploadLocalWordsToSupabase`)
3. Ejecuta la app con internet
4. Deberías ver: `✅ Successfully loaded XXXX words from Supabase`

## 📦 Dependencias Agregadas

```yaml
dependencies:
  supabase_flutter: ^2.8.0    # Cliente de Supabase
  connectivity_plus: ^6.1.0    # Detección de conectividad
  http: ^1.2.2                 # Comunicación HTTP
```

## 🎯 Ventajas de Esta Implementación

1. **Resiliente**: Nunca falla, siempre tiene palabras disponibles
2. **Automático**: No requiere intervención del usuario
3. **Eficiente**: Usa cache local cuando no hay internet
4. **Debugging**: Logs claros para entender qué está pasando
5. **Flexible**: Fácil de configurar o desactivar Supabase

## 🚀 Próximos Pasos

- [ ] Agregar cache en SharedPreferences para palabras de Supabase
- [ ] Sincronización periódica en segundo plano
- [ ] Actualización incremental de palabras
- [ ] Múltiples listas de palabras por dificultad
- [ ] Analytics de uso online/offline
