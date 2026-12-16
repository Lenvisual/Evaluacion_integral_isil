-- ============================================================
-- ACTIVIDAD 4: Contingencia simulada, restauración y verificación
-- Base de datos: CasoPractico_PA4
-- ============================================================

-- ------------------------------------------------------------
-- PASO A: Preparar tabla de prueba y registrar ESTADO INICIAL
-- ------------------------------------------------------------
USE [CasoPractico_PA4];
GO

IF OBJECT_ID(N'dbo.Contingencia_Prueba_PA4', N'U') IS NOT NULL
    DROP TABLE dbo.Contingencia_Prueba_PA4;
GO

CREATE TABLE dbo.Contingencia_Prueba_PA4 (
    IdRegistro INT IDENTITY(1,1) PRIMARY KEY,
    CodigoItem VARCHAR(20) NOT NULL,
    MontoControl DECIMAL(12,2) NOT NULL,
    EstadoRegistro VARCHAR(20) NOT NULL
);
GO

INSERT INTO dbo.Contingencia_Prueba_PA4 (CodigoItem, MontoControl, EstadoRegistro)
VALUES
    ('ITEM-01', 150.00, 'VALIDO'),
    ('ITEM-02', 240.50, 'VALIDO'),
    ('ITEM-03', 310.00, 'VALIDO'),
    ('ITEM-04', 95.50,  'VALIDO');
GO

-- Respaldo FULL y LOG previos a la contingencia
BACKUP DATABASE [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_FULL.bak'
WITH INIT, STATS = 10;
GO

BACKUP LOG [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_LOG.trn'
WITH INIT, STATS = 10;
GO

-- Evidencia 1: Estado ANTES de la contingencia
SELECT
    COUNT(*) AS total_registros,
    SUM(MontoControl) AS suma_montos
FROM dbo.Contingencia_Prueba_PA4;
GO

-- ------------------------------------------------------------
-- PASO B: Simular CONTINGENCIA CONTROLADA (borrado accidental)
-- ------------------------------------------------------------
DELETE FROM dbo.Contingencia_Prueba_PA4
WHERE CodigoItem IN ('ITEM-03', 'ITEM-04');
GO

-- Respaldo de LOG posterior al incidente (para tener cadena completa)
BACKUP LOG [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_LOG_PostIncidente.trn'
WITH INIT, STATS = 10;
GO

-- Evidencia 2: Estado DURANTE / DESPUÉS de la contingencia
SELECT
    COUNT(*) AS total_registros_tras_incidente,
    SUM(MontoControl) AS suma_montos_tras_incidente
FROM dbo.Contingencia_Prueba_PA4;
GO

-- ------------------------------------------------------------
-- PASO C: RESTAURACIÓN desde respaldos en C:\SQLBackups\
-- ------------------------------------------------------------
USE master;
GO

ALTER DATABASE [CasoPractico_PA4] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

RESTORE DATABASE [CasoPractico_PA4]
FROM DISK = N'C:\SQLBackups\CasoPractico_PA4_FULL.bak'
WITH NORECOVERY, REPLACE, STATS = 10;
GO

RESTORE LOG [CasoPractico_PA4]
FROM DISK = N'C:\SQLBackups\CasoPractico_PA4_LOG.trn'
WITH RECOVERY, STATS = 10;
GO

ALTER DATABASE [CasoPractico_PA4] SET MULTI_USER;
GO

-- ------------------------------------------------------------
-- PASO D: VERIFICACIÓN de integridad y disponibilidad final
-- ------------------------------------------------------------
USE [CasoPractico_PA4];
GO

DBCC CHECKDB ([CasoPractico_PA4]) WITH NO_INFOMSGS;
GO

-- Evidencia 3: Estado FINAL recuperado
SELECT
    COUNT(*) AS total_registros_recuperados,
    SUM(MontoControl) AS suma_montos_recuperados
FROM dbo.Contingencia_Prueba_PA4;

SELECT
    name AS base_de_datos,
    state_desc AS estado_bd,
    recovery_model_desc AS modo_recuperacion
FROM sys.databases
WHERE name = N'CasoPractico_PA4';
GO