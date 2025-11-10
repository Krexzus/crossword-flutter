-- ============================================================================
-- SCRIPT SQL PARA AGREGAR SISTEMA DE LEADERBOARD (TABLA DE RECORDS)
-- ============================================================================
-- Este script crea la tabla para guardar los tiempos de los jugadores
-- Proyecto: oybnwimzejtdgjwuddpk.supabase.co
-- ============================================================================

-- ----------------------------------------------------------------------------
-- PASO 1: Crear tabla de records
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS leaderboard (
  -- ID único autoincremental
  id BIGSERIAL PRIMARY KEY,
  
  -- Nombre del jugador
  player_name TEXT NOT NULL,
  
  -- Tiempo en segundos que tardó en completar el crucigrama
  time_seconds INTEGER NOT NULL CHECK (time_seconds > 0),
  
  -- Tamaño del crucigrama (ej: "20x11", "40x22")
  puzzle_size TEXT NOT NULL,
  
  -- Ancho del crucigrama
  puzzle_width INTEGER NOT NULL,
  
  -- Alto del crucigrama
  puzzle_height INTEGER NOT NULL,
  
  -- Total de palabras en el crucigrama
  total_words INTEGER NOT NULL,
  
  -- Letra con la que empezaban las palabras (opcional)
  starting_letter CHAR(1),
  
  -- Timestamp de cuando se completó
  completed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Dispositivo/plataforma (opcional)
  device_info TEXT
);

-- ----------------------------------------------------------------------------
-- PASO 2: Crear índices para mejorar el rendimiento
-- ----------------------------------------------------------------------------

-- Índice para ordenar por mejor tiempo
CREATE INDEX IF NOT EXISTS idx_leaderboard_time ON leaderboard(time_seconds ASC);

-- Índice para filtrar por tamaño de puzzle
CREATE INDEX IF NOT EXISTS idx_leaderboard_size ON leaderboard(puzzle_size);

-- Índice compuesto para ranking por tamaño
CREATE INDEX IF NOT EXISTS idx_leaderboard_size_time ON leaderboard(puzzle_size, time_seconds ASC);

-- Índice para búsquedas por fecha
CREATE INDEX IF NOT EXISTS idx_leaderboard_date ON leaderboard(completed_at DESC);

-- Índice para búsquedas por nombre de jugador
CREATE INDEX IF NOT EXISTS idx_leaderboard_player ON leaderboard(player_name);

-- ----------------------------------------------------------------------------
-- PASO 3: Configurar Row Level Security (RLS)
-- ----------------------------------------------------------------------------

-- Habilitar RLS en la tabla
ALTER TABLE leaderboard ENABLE ROW LEVEL SECURITY;

-- Política: Permitir lectura pública (SELECT)
-- Cualquier usuario puede ver los records
CREATE POLICY "Allow public read leaderboard"
ON leaderboard
FOR SELECT
TO public
USING (true);

-- Política: Permitir inserción pública (INSERT)
-- Cualquier usuario puede agregar su record
CREATE POLICY "Allow public insert leaderboard"
ON leaderboard
FOR INSERT
TO public
WITH CHECK (true);

-- ----------------------------------------------------------------------------
-- PASO 4: Crear funciones útiles para el leaderboard
-- ----------------------------------------------------------------------------

-- Función para obtener el top 10 global
CREATE OR REPLACE FUNCTION get_top_players(limit_count INTEGER DEFAULT 10)
RETURNS TABLE (
  rank BIGINT,
  player_name TEXT,
  time_seconds INTEGER,
  puzzle_size TEXT,
  completed_at TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    ROW_NUMBER() OVER (ORDER BY l.time_seconds ASC) as rank,
    l.player_name,
    l.time_seconds,
    l.puzzle_size,
    l.completed_at
  FROM leaderboard l
  ORDER BY l.time_seconds ASC
  LIMIT limit_count;
END;
$$ LANGUAGE plpgsql;

-- Función para obtener el top 10 por tamaño de puzzle
CREATE OR REPLACE FUNCTION get_top_players_by_size(
  p_size TEXT,
  limit_count INTEGER DEFAULT 10
)
RETURNS TABLE (
  rank BIGINT,
  player_name TEXT,
  time_seconds INTEGER,
  completed_at TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    ROW_NUMBER() OVER (ORDER BY l.time_seconds ASC) as rank,
    l.player_name,
    l.time_seconds,
    l.completed_at
  FROM leaderboard l
  WHERE l.puzzle_size = p_size
  ORDER BY l.time_seconds ASC
  LIMIT limit_count;
END;
$$ LANGUAGE plpgsql;

-- Función para obtener el mejor tiempo de un jugador
CREATE OR REPLACE FUNCTION get_player_best_time(p_name TEXT)
RETURNS TABLE (
  best_time INTEGER,
  puzzle_size TEXT,
  completed_at TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    l.time_seconds as best_time,
    l.puzzle_size,
    l.completed_at
  FROM leaderboard l
  WHERE l.player_name = p_name
  ORDER BY l.time_seconds ASC
  LIMIT 1;
END;
$$ LANGUAGE plpgsql;

-- Función para obtener estadísticas generales
CREATE OR REPLACE FUNCTION get_leaderboard_stats()
RETURNS TABLE (
  total_records BIGINT,
  total_players BIGINT,
  best_time INTEGER,
  average_time NUMERIC,
  most_popular_size TEXT
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    COUNT(*) as total_records,
    COUNT(DISTINCT player_name) as total_players,
    MIN(time_seconds) as best_time,
    ROUND(AVG(time_seconds), 2) as average_time,
    (SELECT puzzle_size FROM leaderboard GROUP BY puzzle_size ORDER BY COUNT(*) DESC LIMIT 1) as most_popular_size
  FROM leaderboard;
END;
$$ LANGUAGE plpgsql;

-- ----------------------------------------------------------------------------
-- PASO 5: Insertar datos de ejemplo (opcional)
-- ----------------------------------------------------------------------------

-- Algunos records de ejemplo
INSERT INTO leaderboard (player_name, time_seconds, puzzle_size, puzzle_width, puzzle_height, total_words, starting_letter) VALUES
  ('Juan', 45, '20x11', 20, 11, 8, 'M'),
  ('María', 52, '20x11', 20, 11, 8, 'P'),
  ('Carlos', 38, '20x11', 20, 11, 8, 'B'),
  ('Ana', 67, '40x22', 40, 22, 15, 'T'),
  ('Pedro', 89, '40x22', 40, 22, 15, 'L')
ON CONFLICT DO NOTHING;

-- ----------------------------------------------------------------------------
-- CONSULTAS ÚTILES PARA VERIFICAR
-- ----------------------------------------------------------------------------

-- Ver todos los records
-- SELECT * FROM leaderboard ORDER BY time_seconds ASC LIMIT 20;

-- Ver top 10 global
-- SELECT * FROM get_top_players(10);

-- Ver top 10 para puzzles 20x11
-- SELECT * FROM get_top_players_by_size('20x11', 10);

-- Ver mejor tiempo de un jugador
-- SELECT * FROM get_player_best_time('Juan');

-- Ver estadísticas generales
-- SELECT * FROM get_leaderboard_stats();

-- Ver records de hoy
-- SELECT * FROM leaderboard 
-- WHERE completed_at >= CURRENT_DATE 
-- ORDER BY time_seconds ASC;

-- Ver records de esta semana
-- SELECT * FROM leaderboard 
-- WHERE completed_at >= CURRENT_DATE - INTERVAL '7 days'
-- ORDER BY time_seconds ASC;

-- Ver ranking por letra inicial
-- SELECT starting_letter, COUNT(*) as count, MIN(time_seconds) as best_time
-- FROM leaderboard
-- GROUP BY starting_letter
-- ORDER BY count DESC;

-- ============================================================================
-- FIN DEL SCRIPT
-- ============================================================================

-- PRÓXIMOS PASOS:
-- 1. Ejecuta este script en tu Supabase SQL Editor
-- 2. Verifica que la tabla se creó correctamente
-- 3. La app Flutter automáticamente podrá guardar records cuando se complete un puzzle
