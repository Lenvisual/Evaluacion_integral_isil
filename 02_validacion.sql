-- ============================================================
-- PRUEBAS DE VALIDACIÓN (ejecutar UNA POR UNA)
-- ============================================================

USE [CasoPractico_PA4];
GO

-- PRUEBA 1: Modo de recuperación (debe ser FULL)
SELECT name, recovery_model_desc
FROM sys.databases
WHERE name = N'CasoPractico_PA4';

-- PRUEBA 2: Integridad de la base (sin errores)
DBCC CHECKDB ([CasoPractico_PA4]) WITH NO_INFOMSGS;

-- PRUEBA 3: Clientes (debe ser 3)
SELECT COUNT(*) AS clientes FROM dbo.Clientes;

-- PRUEBA 4: Productos (debe ser 3)
SELECT COUNT(*) AS productos FROM dbo.Productos;

-- PRUEBA 5: Operaciones (debe ser 4)
SELECT COUNT(*) AS operaciones FROM dbo.Operaciones;

-- PRUEBA 6: Contingencia restaurada (4 registros, 796.00)
SELECT COUNT(*) AS registros_contingencia,
       SUM(MontoControl) AS suma_montos
FROM dbo.Contingencia_Prueba_PA4;

-- PRUEBA 7: ITEM-03 e ITEM-04 reaparecieron
SELECT * FROM dbo.Contingencia_Prueba_PA4
WHERE CodigoItem IN ('ITEM-03','ITEM-04');

-- PRUEBA 8: Historial de backups
SELECT database_name, type, backup_finish_date, physical_device_name
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily bmf ON bs.media_set_id = bmf.media_set_id
WHERE database_name = N'CasoPractico_PA4'
ORDER BY backup_finish_date DESC;
