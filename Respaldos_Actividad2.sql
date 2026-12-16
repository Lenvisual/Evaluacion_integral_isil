-- ============================================================
-- ACTIVIDAD 2: Estrategia de copias de seguridad (SQL Server Express)
-- Base de datos: CasoPractico_PA4
-- ============================================================

-- 1. Asegurar modo de recuperación completa para permitir respaldos de LOG
ALTER DATABASE [CasoPractico_PA4] SET RECOVERY FULL;
GO

-- 2. Respaldo COMPLETO (FULL) - sin COMPRESSION para Express Edition
BACKUP DATABASE [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_FULL.bak'
WITH INIT, STATS = 10;
GO

-- 3. Respaldo DIFERENCIAL (DIFF)
BACKUP DATABASE [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_DIFF.bak'
WITH DIFFERENTIAL, INIT, STATS = 10;
GO

-- 4. Respaldo de REGISTRO DE TRANSACCIONES (LOG)
BACKUP LOG [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_LOG.trn'
WITH INIT, STATS = 10;
GO

-- 5. Verificación del historial de respaldos en msdb
SELECT TOP (10)
    database_name,
    type AS tipo_respaldo, -- D = Full, I = Differential, L = Log
    backup_start_date,
    backup_finish_date,
    physical_device_name
FROM msdb.dbo.backupset bs
INNER JOIN msdb.dbo.backupmediafamily bmf
    ON bs.media_set_id = bmf.media_set_id
WHERE bs.database_name = N'CasoPractico_PA4'
ORDER BY bs.backup_start_date DESC;
GO