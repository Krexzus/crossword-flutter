# ✅ Verificación de Configuración de Supabase

## Estado de tu Configuración

### 🎯 Credenciales Configuradas

```dart
URL: https://oybnwimzejtdgjwuddpk.supabase.co
Key: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**✅ Estado:** Credenciales correctamente configuradas en el código

---

## 📋 Script SQL para Crear la Tabla

### Opción Rápida (Solo la tabla básica)

Copia y pega esto en el **SQL Editor** de Supabase:

```sql
-- Crear tabla words
CREATE TABLE IF NOT EXISTS words (
  id BIGSERIAL PRIMARY KEY,
  word TEXT NOT NULL UNIQUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Crear índices
CREATE INDEX IF NOT EXISTS idx_words_word ON words(word);
CREATE INDEX IF NOT EXISTS idx_words_length ON words(LENGTH(word));

-- Habilitar RLS (Row Level Security)
ALTER TABLE words ENABLE ROW LEVEL SECURITY;

-- Permitir lectura pública
CREATE POLICY "Allow public read access"
ON words
FOR SELECT
TO public
USING (true);

-- Permitir escritura pública (necesario para subir palabras)
CREATE POLICY "Allow public insert access"
ON words
FOR INSERT
TO public
WITH CHECK (true);
```

### Opción Completa (Con todas las características)

Para el script completo con triggers y más funcionalidades, usa el archivo:
📄 `docs/supabase_setup.sql`

---

## 🚀 Pasos para Configurar (Rápido)

### 1️⃣ Ir a Supabase
- Ve a: https://app.supabase.com
- Selecciona tu proyecto: `oybnwimzejtdgjwuddpk`

### 2️⃣ Abrir SQL Editor
- En el menú lateral: **SQL Editor**
- Click en: **New query**

### 3️⃣ Ejecutar Script
- Pega el SQL de arriba
- Click en: **Run** (o Ctrl+Enter)

### 4️⃣ Verificar
- Ve a: **Table Editor**
- Deberías ver la tabla **"words"** creada
- Inicialmente estará vacía

---

## 📤 Subir Palabras a Supabase

### Método Automático (Recomendado)

Agrega este botón temporal en tu app Flutter:

```dart
// En algún widget, por ejemplo en la AppBar
IconButton(
  icon: Icon(Icons.cloud_upload),
  onPressed: () async {
    final wordService = WordService();
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Subiendo palabras a Supabase...')),
      );
      
      await wordService.uploadLocalWordsToSupabase();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ Palabras subidas exitosamente!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error: $e')),
      );
    }
  },
  tooltip: 'Subir palabras a Supabase',
)
```

**⚠️ Nota:** Este proceso subirá ~267,750 palabras y puede tardar varios minutos.

---

## 🔍 Ver los Logs de Conexión

Para ver los logs de debug en Flutter, busca estos mensajes en la consola:

```
✅ Supabase initialized successfully
🔍 Starting word loading process...
🟢 Internet connection detected
☁️ Attempting to load from Supabase...
```

Si no los ves, es porque tu app está usando el modo release. Para verlos en modo debug, ejecuta:

```bash
flutter run --debug
```

---

## 🧪 Verificar que Funciona

### Test en Supabase

Después de ejecutar el SQL, verifica en el **SQL Editor**:

```sql
-- Ver información de la tabla
SELECT 
  table_name,
  column_name,
  data_type,
  is_nullable
FROM information_schema.columns
WHERE table_name = 'words';

-- Ver políticas RLS
SELECT * FROM pg_policies WHERE tablename = 'words';
```

### Test en tu App

1. Asegúrate de tener internet
2. Reinicia la app
3. Observa los logs para ver:
   - ✅ Si se conectó a Supabase
   - ⚠️ Si usó palabras locales como fallback

---

## 📊 Consultas Útiles

Después de subir las palabras, puedes ejecutar:

```sql
-- Total de palabras
SELECT COUNT(*) as total FROM words;

-- Palabras por longitud
SELECT 
  LENGTH(word) as length,
  COUNT(*) as count
FROM words
GROUP BY LENGTH(word)
ORDER BY length;

-- Primeras 20 palabras
SELECT word FROM words ORDER BY word LIMIT 20;

-- Palabras más largas
SELECT word, LENGTH(word) as len 
FROM words 
ORDER BY len DESC 
LIMIT 10;

-- Palabras más cortas
SELECT word, LENGTH(word) as len 
FROM words 
ORDER BY len ASC 
LIMIT 10;
```

---

## 🎯 Resumen

### ✅ Lo que YA tienes
- [x] Credenciales configuradas en el código
- [x] App lista para conectarse
- [x] Sistema de fallback implementado
- [x] Logs de debugging

### ⏳ Lo que FALTA hacer
- [ ] Ejecutar el script SQL en Supabase
- [ ] Subir las palabras desde la app
- [ ] Verificar que todo funciona

### 🚀 Próximo Paso INMEDIATO

**Ejecuta el script SQL** (5 minutos):
1. Abre SQL Editor en Supabase
2. Copia y pega el SQL de arriba
3. Click en Run
4. ¡Listo!

Después de eso, tu app podrá:
- ✅ Detectar internet automáticamente
- ✅ Cargar palabras desde Supabase (cuando estén subidas)
- ✅ Usar palabras locales como fallback
- ✅ Funcionar offline sin problemas

---

## 📱 Estado Actual de la App

Según los logs que veo, tu app está:
- ✅ Ejecutándose correctamente
- ✅ Generando crucigramas (ej: "40 x 22 in 23s", "20 x 11 in 7s")
- ✅ Funcionando con palabras locales

Solo falta configurar Supabase para que use la nube cuando tenga internet.

---

## 💡 Tip Pro

Después de subir las palabras, puedes:
1. **Eliminar el botón de subida** (ya no lo necesitas)
2. **Agregar más palabras** cuando quieras
3. **Actualizar palabras** sin actualizar la app
4. **Ver estadísticas** de uso en el Dashboard de Supabase

¡Tu app está a un script SQL de estar completamente conectada a la nube! 🚀
