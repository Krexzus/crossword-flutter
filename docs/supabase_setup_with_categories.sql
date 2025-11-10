-- ============================================================================
-- SCRIPT SQL MEJORADO PARA SUPABASE CON CATEGORÍAS
-- ============================================================================
-- Este script crea un sistema de palabras con categorías para crucigramas
-- Proyecto: oybnwimzejtdgjwuddpk.supabase.co
-- ============================================================================

-- ----------------------------------------------------------------------------
-- PASO 1: Crear tabla de categorías
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS categories (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insertar categorías predefinidas
INSERT INTO categories (name, description) VALUES
  ('animales', 'Palabras relacionadas con animales'),
  ('comida', 'Palabras relacionadas con alimentos y bebidas'),
  ('deportes', 'Palabras relacionadas con deportes'),
  ('tecnologia', 'Palabras relacionadas con tecnología'),
  ('naturaleza', 'Palabras relacionadas con la naturaleza'),
  ('general', 'Palabras generales sin categoría específica')
ON CONFLICT (name) DO NOTHING;

-- ----------------------------------------------------------------------------
-- PASO 2: Crear tabla de palabras mejorada con categorías
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS words (
  -- ID único autoincremental
  id BIGSERIAL PRIMARY KEY,
  
  -- La palabra en sí (única, no puede haber duplicados)
  word TEXT NOT NULL UNIQUE,
  
  -- Categoría de la palabra (relación con tabla categories)
  category_id BIGINT REFERENCES categories(id) ON DELETE SET NULL,
  
  -- Dificultad (1=fácil, 2=media, 3=difícil)
  difficulty INTEGER DEFAULT 1 CHECK (difficulty BETWEEN 1 AND 3),
  
  -- Frecuencia de uso (opcional, para priorizar palabras comunes)
  frequency INTEGER DEFAULT 0,
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- PASO 3: Crear índices para mejorar el rendimiento
-- ----------------------------------------------------------------------------

-- Índice en la columna 'word' para búsquedas rápidas
CREATE INDEX IF NOT EXISTS idx_words_word ON words(word);

-- Índice en 'category_id' para filtrar por categoría
CREATE INDEX IF NOT EXISTS idx_words_category ON words(category_id);

-- Índice en 'difficulty' para filtrar por dificultad
CREATE INDEX IF NOT EXISTS idx_words_difficulty ON words(difficulty);

-- Índice para búsquedas por longitud de palabra
CREATE INDEX IF NOT EXISTS idx_words_length ON words(LENGTH(word));

-- Índice compuesto para búsquedas complejas
CREATE INDEX IF NOT EXISTS idx_words_category_length ON words(category_id, LENGTH(word));

-- Índice para la primera letra (útil para tu sistema actual)
CREATE INDEX IF NOT EXISTS idx_words_first_letter ON words(LOWER(SUBSTRING(word, 1, 1)));

-- ----------------------------------------------------------------------------
-- PASO 4: Configurar Row Level Security (RLS)
-- ----------------------------------------------------------------------------

-- Habilitar RLS en ambas tablas
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE words ENABLE ROW LEVEL SECURITY;

-- Políticas para 'categories'
CREATE POLICY "Allow public read categories"
ON categories
FOR SELECT
TO public
USING (true);

-- Políticas para 'words'
CREATE POLICY "Allow public read words"
ON words
FOR SELECT
TO public
USING (true);

CREATE POLICY "Allow public insert words"
ON words
FOR INSERT
TO public
WITH CHECK (true);

-- ----------------------------------------------------------------------------
-- PASO 5: Crear funciones útiles
-- ----------------------------------------------------------------------------

-- Función para actualizar 'updated_at' automáticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para actualizar updated_at
CREATE TRIGGER update_words_updated_at
BEFORE UPDATE ON words
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

-- Función para obtener palabras por letra inicial
CREATE OR REPLACE FUNCTION get_words_by_letter(letter CHAR)
RETURNS TABLE (
  id BIGINT,
  word TEXT,
  category_name TEXT,
  difficulty INTEGER
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    w.id,
    w.word,
    c.name as category_name,
    w.difficulty
  FROM words w
  LEFT JOIN categories c ON w.category_id = c.id
  WHERE LOWER(SUBSTRING(w.word, 1, 1)) = LOWER(letter);
END;
$$ LANGUAGE plpgsql;

-- Función para obtener palabras por categoría
CREATE OR REPLACE FUNCTION get_words_by_category(cat_name TEXT)
RETURNS TABLE (
  id BIGINT,
  word TEXT,
  difficulty INTEGER
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    w.id,
    w.word,
    w.difficulty
  FROM words w
  JOIN categories c ON w.category_id = c.id
  WHERE c.name = cat_name;
END;
$$ LANGUAGE plpgsql;

-- Función para obtener estadísticas de palabras
CREATE OR REPLACE FUNCTION get_word_statistics()
RETURNS TABLE (
  category_name TEXT,
  word_count BIGINT,
  avg_length NUMERIC
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    c.name as category_name,
    COUNT(w.id) as word_count,
    ROUND(AVG(LENGTH(w.word)), 2) as avg_length
  FROM categories c
  LEFT JOIN words w ON c.id = w.category_id
  GROUP BY c.name
  ORDER BY word_count DESC;
END;
$$ LANGUAGE plpgsql;

-- ----------------------------------------------------------------------------
-- PASO 6: Insertar datos de ejemplo (opcional)
-- ----------------------------------------------------------------------------

-- Obtener IDs de categorías
DO $$
DECLARE
  cat_general BIGINT;
  cat_animales BIGINT;
  cat_comida BIGINT;
BEGIN
  SELECT id INTO cat_general FROM categories WHERE name = 'general';
  SELECT id INTO cat_animales FROM categories WHERE name = 'animales';
  SELECT id INTO cat_comida FROM categories WHERE name = 'comida';
  
  -- Insertar algunas palabras de ejemplo
  INSERT INTO words (word, category_id, difficulty) VALUES
    ('gato', cat_animales, 1),
    ('perro', cat_animales, 1),
    ('elefante', cat_animales, 2),
    ('pizza', cat_comida, 1),
    ('hamburguesa', cat_comida, 2),
    ('crossword', cat_general, 2),
    ('flutter', cat_general, 2)
  ON CONFLICT (word) DO NOTHING;
END $$;

-- ----------------------------------------------------------------------------
-- CONSULTAS ÚTILES PARA VERIFICAR
-- ----------------------------------------------------------------------------

-- Ver todas las categorías
-- SELECT * FROM categories;

-- Ver palabras con sus categorías
-- SELECT w.word, c.name as category, w.difficulty 
-- FROM words w 
-- LEFT JOIN categories c ON w.category_id = c.id 
-- LIMIT 20;

-- Contar palabras por categoría
-- SELECT c.name, COUNT(w.id) as total 
-- FROM categories c 
-- LEFT JOIN words w ON c.id = w.category_id 
-- GROUP BY c.name;

-- Obtener palabras que empiezan con 'a'
-- SELECT * FROM get_words_by_letter('a') LIMIT 10;

-- Obtener estadísticas
-- SELECT * FROM get_word_statistics();

-- Ver palabras por longitud y categoría
-- SELECT c.name, LENGTH(w.word) as length, COUNT(*) as count
-- FROM words w
-- LEFT JOIN categories c ON w.category_id = c.id
-- GROUP BY c.name, LENGTH(w.word)
-- ORDER BY c.name, length;

-- ============================================================================
-- FIN DEL SCRIPT
-- ============================================================================

-- PRÓXIMOS PASOS:
-- 1. Ejecuta primero 'supabase_delete_all_words.sql' para limpiar la tabla actual
-- 2. Luego ejecuta este script para crear el nuevo esquema con categorías
-- 3. Modifica tu app Flutter para trabajar con el nuevo esquema
-- 4. Puedes agregar palabras con categoría usando:
--    INSERT INTO words (word, category_id, difficulty) 
--    VALUES ('palabra', (SELECT id FROM categories WHERE name = 'general'), 1);
