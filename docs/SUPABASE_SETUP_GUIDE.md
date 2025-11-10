# 📋 Guía de Configuración de Supabase - Paso a Paso

## ✅ Estado Actual de tu Configuración

**Proyecto Supabase:** `oybnwimzejtdgjwuddpk.supabase.co`  
**Estado:** ✅ Credenciales configuradas correctamente

---

## 🚀 Pasos para Completar la Configuración

### Paso 1: Acceder al Editor SQL de Supabase

1. Ve a tu proyecto en [https://supabase.com](https://supabase.com)
2. En el menú lateral izquierdo, haz clic en **"SQL Editor"** (ícono de base de datos)
3. Haz clic en **"New query"** (Nueva consulta)

### Paso 2: Ejecutar el Script SQL

1. **Copia todo el contenido** del archivo `docs/supabase_setup.sql`
2. **Pégalo** en el editor SQL de Supabase
3. Haz clic en **"Run"** o presiona `Ctrl+Enter` (Cmd+Enter en Mac)

**¿Qué hace este script?**
- ✅ Crea la tabla `words` con estructura optimizada
- ✅ Agrega índices para búsquedas rápidas
- ✅ Configura Row Level Security (RLS) para acceso público de lectura
- ✅ Crea triggers para actualizar timestamps automáticamente

### Paso 3: Verificar que la Tabla se Creó

1. Ve a **"Table Editor"** en el menú lateral
2. Deberías ver la tabla **"words"** en la lista
3. La tabla estará vacía inicialmente

### Paso 4: Subir las Palabras desde tu App Flutter

Tienes dos opciones para poblar la base de datos:

#### Opción A: Desde la Aplicación Flutter (Recomendado)

Crea un botón temporal o ejecuta esto una vez en tu app:

```dart
// En algún lugar de tu código, por ejemplo en un botón de admin
Future<void> uploadWords() async {
  final wordService = WordService();
  try {
    await wordService.uploadLocalWordsToSupabase();
    print('✅ Palabras subidas exitosamente');
  } catch (e) {
    print('❌ Error: $e');
  }
}
```

**Nota:** Este proceso puede tardar varios minutos ya que subirá ~267,750 palabras.

#### Opción B: Manualmente desde Supabase (Más lento)

Si prefieres hacerlo desde Supabase:

1. Ve a **"Table Editor"** → **"words"**
2. Haz clic en **"Insert"** → **"Insert row"**
3. Agrega palabras una por una (no práctico para miles de palabras)

**Recomendación:** Usa la Opción A para cargar todas las palabras automáticamente.

---

## 🧪 Verificar que Todo Funciona

### Test 1: Verificar la Conexión

La app ya debería estar conectando automáticamente. Busca estos logs al iniciar:

```
✅ Supabase initialized successfully
🔍 Starting word loading process...
🟢 Internet connection detected: [ConnectivityResult.wifi]
☁️ Internet available, attempting to load from Supabase...
```

### Test 2: Consulta Manual en Supabase

Ve al **SQL Editor** y ejecuta:

```sql
-- Ver total de palabras
SELECT COUNT(*) as total_words FROM words;

-- Ver primeras 10 palabras
SELECT * FROM words ORDER BY word LIMIT 10;

-- Ver distribución por longitud
SELECT 
  LENGTH(word) as length, 
  COUNT(*) as count 
FROM words 
GROUP BY LENGTH(word) 
ORDER BY length;
```

---

## 📊 Estructura de tu Base de Datos

```
words
├── id (BIGSERIAL)          → ID único autoincremental
├── word (TEXT)             → La palabra (única, no duplicados)
├── created_at (TIMESTAMP)  → Cuándo se agregó
└── updated_at (TIMESTAMP)  → Última actualización

Índices:
├── PRIMARY KEY on id
├── UNIQUE on word
├── idx_words_word          → Para búsquedas rápidas
├── idx_words_created_at    → Para ordenar por fecha
└── idx_words_length        → Para filtrar por longitud
```

---

## 🔒 Seguridad Configurada

**Row Level Security (RLS):** ✅ Habilitado

**Políticas:**
- ✅ **Lectura pública:** Cualquiera puede leer palabras (necesario para la app)
- ⚠️ **Escritura restringida:** Solo usuarios autenticados pueden modificar (opcional)

**¿Es seguro?**
- ✅ Tu `anonKey` es segura para usar en el cliente
- ✅ Las palabras son públicas (no hay datos sensibles)
- ✅ Nadie puede modificar los datos sin autenticación

---

## 🎯 Siguiente Paso

1. **Ejecuta el SQL** en Supabase (Paso 2 arriba)
2. **Reinicia tu app** Flutter
3. **Ejecuta** la función de carga de palabras (Paso 4, Opción A)
4. **Verifica** en Supabase que las palabras se cargaron
5. **¡Disfruta!** Tu app ahora cargará palabras desde la nube

---

## 🐛 Problemas Comunes

### Error: "Table not found"
**Solución:** Ejecuta el script SQL completo en el SQL Editor

### Error: "RLS policy violation"
**Solución:** Asegúrate de que las políticas RLS estén configuradas (incluidas en el script)

### Error: "Network error"
**Solución:** Verifica que tengas internet y que las credenciales sean correctas

### La app sigue usando palabras locales
**Solución:** 
1. Verifica que la tabla exista y tenga datos
2. Revisa los logs de la app para ver qué está pasando
3. Asegúrate de tener internet

---

## 📝 Resumen de tu Configuración

```
✅ Proyecto: oybnwimzejtdgjwuddpk.supabase.co
✅ Credenciales en: lib/config/supabase_config.dart
✅ Script SQL en: docs/supabase_setup.sql
⏳ Pendiente: Ejecutar SQL y cargar palabras
```

**Estado Actual:** Tu app está lista para conectarse. Solo falta ejecutar el SQL y cargar las palabras.

---

## 🎉 Una Vez Completado

Después de completar todos los pasos, tu app:

- ✅ Verificará internet automáticamente
- ✅ Cargará 267,750 palabras desde Supabase (si hay internet)
- ✅ Usará palabras locales como fallback (si no hay internet)
- ✅ Mostrará logs claros de lo que está haciendo
- ✅ Funcionará offline sin problemas

¡Estás a solo un script SQL de distancia de tener tu app completamente conectada a la nube! 🚀
