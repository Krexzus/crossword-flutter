-- ============================================================================
-- SCRIPT SQL PARA CONFIGURAR SUPABASE - CROSSWORD PUZZLE APP
-- ============================================================================
-- Este script crea la tabla necesaria para almacenar palabras en Supabase
-- Proyecto: oybnwimzejtdgjwuddpk.supabase.co
-- ============================================================================

-- ----------------------------------------------------------------------------
-- PASO 1: Crear la tabla 'words'
-- ----------------------------------------------------------------------------
-- Esta tabla almacenará todas las palabras disponibles para los crucigramas

CREATE TABLE IF NOT EXISTS words (
  -- ID único autoincremental
  id BIGSERIAL PRIMARY KEY,
  
  -- La palabra en sí (única, no puede haber duplicados)
  word TEXT NOT NULL UNIQUE,
  
  -- Timestamp de cuando se creó el registro (opcional pero útil)
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Timestamp de última actualización (opcional)
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- PASO 2: Crear índices para mejorar el rendimiento
-- ----------------------------------------------------------------------------

-- Índice en la columna 'word' para búsquedas rápidas
CREATE INDEX IF NOT EXISTS idx_words_word ON words(word);

-- Índice en 'created_at' si necesitas ordenar por fecha
CREATE INDEX IF NOT EXISTS idx_words_created_at ON words(created_at DESC);

-- Índice para búsquedas por longitud de palabra (útil para crucigramas)
CREATE INDEX IF NOT EXISTS idx_words_length ON words(LENGTH(word));

-- ----------------------------------------------------------------------------
-- PASO 3: Configurar Row Level Security (RLS)
-- ----------------------------------------------------------------------------
-- Importante: Supabase requiere políticas de seguridad para acceder a los datos

-- Habilitar RLS en la tabla
ALTER TABLE words ENABLE ROW LEVEL SECURITY;

-- Política: Permitir lectura pública (SELECT)
-- Cualquier usuario puede leer las palabras
CREATE POLICY "Allow public read access"
ON words
FOR SELECT
TO public
USING (true);

-- Política: Permitir inserción pública (INSERT)
-- Necesario para subir palabras desde la app
CREATE POLICY "Allow public insert access"
ON words
FOR INSERT
TO public
WITH CHECK (true);

-- Política: Permitir inserción solo para usuarios autenticados (alternativa)
-- Descomenta esta y comenta la anterior si prefieres más seguridad
-- CREATE POLICY "Allow authenticated insert"
-- ON words
-- FOR INSERT
-- TO authenticated
-- WITH CHECK (true);

-- Política: Permitir actualización solo para usuarios autenticados (opcional)
-- CREATE POLICY "Allow authenticated update"
-- ON words
-- FOR UPDATE
-- TO authenticated
-- USING (true)
-- WITH CHECK (true);

-- Política: Permitir eliminación solo para usuarios autenticados (opcional)
-- CREATE POLICY "Allow authenticated delete"
-- ON words
-- FOR DELETE
-- TO authenticated
-- USING (true);

-- ----------------------------------------------------------------------------
-- PASO 4: Crear función para actualizar 'updated_at' automáticamente
-- ----------------------------------------------------------------------------

-- Función que actualiza el campo updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger que ejecuta la función antes de cada UPDATE
CREATE TRIGGER update_words_updated_at
BEFORE UPDATE ON words
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

-- ----------------------------------------------------------------------------
-- PASO 5: Insertar datos de ejemplo (opcional)
-- ----------------------------------------------------------------------------
-- Descomenta estas líneas si quieres agregar algunas palabras de prueba

-- INSERT INTO words (word) VALUES
--   ('crossword'),
--   ('puzzle'),
--   ('flutter'),
--   ('supabase'),
--   ('database'),
--   ('programming'),
--   ('developer'),
--   ('application'),
--   ('mobile'),
--   ('internet')
-- ON CONFLICT (word) DO NOTHING;

-- ----------------------------------------------------------------------------
-- CONSULTAS ÚTILES PARA VERIFICAR
-- ----------------------------------------------------------------------------

-- Ver todas las palabras
-- SELECT * FROM words ORDER BY word LIMIT 10;

-- Contar total de palabras
-- SELECT COUNT(*) as total_words FROM words;

-- Ver palabras por longitud
-- SELECT LENGTH(word) as length, COUNT(*) as count 
-- FROM words 
-- GROUP BY LENGTH(word) 
-- ORDER BY length;

-- Buscar palabras que empiecen con una letra específica
-- SELECT * FROM words WHERE word LIKE 'a%' LIMIT 10;

-- Ver palabras agregadas recientemente
-- SELECT * FROM words ORDER BY created_at DESC LIMIT 10;

-- ----------------------------------------------------------------------------
-- PASO 6: Información adicional
-- ----------------------------------------------------------------------------

-- IMPORTANTE: Después de ejecutar este script:
-- 1. Verifica que la tabla se creó correctamente
-- 2. Prueba las políticas de RLS desde tu aplicación
-- 3. Usa la función uploadLocalWordsToSupabase() en tu app Flutter
--    para subir el archivo words.txt completo a Supabase

-- Para subir palabras desde Flutter, ejecuta esto una vez:
-- ```dart
-- final wordService = WordService();
-- await wordService.uploadLocalWordsToSupabase();
-- ```

-- Esto subirá las ~267,750 palabras del archivo SOWPODS a tu base de datos

-- ============================================================================
-- FIN DEL SCRIPT
-- ============================================================================
