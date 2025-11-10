-- ============================================================================
-- SCRIPT SQL PARA ELIMINAR TODAS LAS PALABRAS DE SUPABASE
-- ============================================================================
-- Este script elimina todos los registros de la tabla 'words'
-- Proyecto: oybnwimzejtdgjwuddpk.supabase.co
-- ============================================================================

-- ADVERTENCIA: Esta operación NO se puede deshacer
-- Asegúrate de que realmente quieres eliminar todas las palabras

-- ----------------------------------------------------------------------------
-- Eliminar todas las palabras
-- ----------------------------------------------------------------------------

DELETE FROM words;

-- ----------------------------------------------------------------------------
-- Verificar que se eliminaron todas las palabras
-- ----------------------------------------------------------------------------

-- Debería devolver 0
SELECT COUNT(*) as total_words FROM words;

-- ----------------------------------------------------------------------------
-- OPCIONAL: Reiniciar el contador de ID
-- ----------------------------------------------------------------------------
-- Esto hace que el próximo registro insertado tenga ID = 1

ALTER SEQUENCE words_id_seq RESTART WITH 1;

-- ============================================================================
-- FIN DEL SCRIPT
-- ============================================================================
-- Después de ejecutar este script, la tabla 'words' estará vacía
-- y lista para recibir nuevas palabras con el sistema de categorías
