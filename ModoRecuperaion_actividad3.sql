-- ============================================================
-- ACTIVIDAD 3: Verificación y configuración del modo de recuperación
-- Base de datos: CasoPractico_PA4
-- ============================================================

-- Asegurar que la base de datos esté en modo FULL
ALTER DATABASE [CasoPractico_PA4] SET RECOVERY FULL;
GO

-- Verificar el modo de recuperación actual y el estado de la base de datos
SELECT
    name AS base_de_datos,
    recovery_model_desc AS modo_recuperacion,
    state_desc AS estado_bd,
    log_reuse_wait_desc AS espera_reutilizacion_log
FROM sys.databases
WHERE name = N'CasoPractico_PA4';
GO