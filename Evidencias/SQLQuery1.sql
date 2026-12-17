-- ============================================================
-- EF 30627 — PROGRAMACIÓN AVANZADA DE BASE DE DATOS
-- Solución integral: diagnóstico, backups, modo recuperación,
-- contingencia, restauración y validación
-- Base: CasoPractico_PA4
-- ============================================================

-- ------------------------------------------------------------
-- PASO 0: Crear/verificar base de datos y objetos base
-- ------------------------------------------------------------
IF DB_ID(N'CasoPractico_PA4') IS NULL
BEGIN
    CREATE DATABASE [CasoPractico_PA4];
END
GO

USE [CasoPractico_PA4];
GO

-- Tabla Clientes
IF OBJECT_ID(N'dbo.Clientes', N'U') IS NULL
CREATE TABLE dbo.Clientes (
    ClienteID INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL,
    Email VARCHAR(150),
    FechaRegistro DATETIME DEFAULT GETDATE()
);
GO

-- Tabla Productos
IF OBJECT_ID(N'dbo.Productos', N'U') IS NULL
CREATE TABLE dbo.Productos (
    ProductoID INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL,
    Precio DECIMAL(10,2) NOT NULL,
    Stock INT DEFAULT 0
);
GO

-- Tabla Operaciones
IF OBJECT_ID(N'dbo.Operaciones', N'U') IS NULL
CREATE TABLE dbo.Operaciones (
    OperacionID INT IDENTITY(1,1) PRIMARY KEY,
    ClienteID INT FOREIGN KEY REFERENCES dbo.Clientes(ClienteID),
    ProductoID INT FOREIGN KEY REFERENCES dbo.Productos(ProductoID),
    Cantidad INT NOT NULL,
    FechaOperacion DATETIME DEFAULT GETDATE()
);
GO

-- Datos de prueba
IF NOT EXISTS (SELECT 1 FROM dbo.Clientes)
INSERT INTO dbo.Clientes (Nombre, Email) VALUES
('Cliente A','a@test.com'),('Cliente B','b@test.com'),('Cliente C','c@test.com');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Productos)
INSERT INTO dbo.Productos (Nombre, Precio, Stock) VALUES
('Producto X',50.00,100),('Producto Y',75.50,200),('Producto Z',30.00,150);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Operaciones)
INSERT INTO dbo.Operaciones (ClienteID, ProductoID, Cantidad) VALUES
(1,1,2),(2,2,1),(3,3,5);
GO

-- ------------------------------------------------------------
-- PASO 1: Modo de recuperación (Actividad 3)
-- ------------------------------------------------------------
SELECT name, recovery_model_desc
FROM sys.databases
WHERE name = N'CasoPractico_PA4';
GO

ALTER DATABASE [CasoPractico_PA4] SET RECOVERY FULL;
GO

SELECT name, recovery_model_desc
FROM sys.databases
WHERE name = N'CasoPractico_PA4';
GO

-- ------------------------------------------------------------
-- PASO 2: Estrategia de copias de seguridad (Actividad 2)
-- ------------------------------------------------------------
-- Asegurar carpeta de backups (ejecutar una vez en el servidor)
-- Si no existe C:\SQLBackups, créala manualmente antes de ejecutar.

-- 2.1 Copia FULL (línea base)
BACKUP DATABASE [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_FULL.bak'
WITH INIT, STATS = 10;
GO

-- 2.2 Cambios de datos (para que la diferencial capture algo)
INSERT INTO dbo.Operaciones (ClienteID, ProductoID, Cantidad) VALUES (1,2,3);
GO

-- 2.3 Copia DIFERENCIAL
BACKUP DATABASE [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_DIFF.bak'
WITH DIFFERENTIAL, INIT, STATS = 10;
GO

-- 2.4 Cambios adicionales
UPDATE dbo.Productos SET Stock = Stock - 1 WHERE ProductoID = 1;
GO

-- 2.5 Copia LOG
BACKUP LOG [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_LOG.trn'
WITH INIT, STATS = 10;
GO

-- ------------------------------------------------------------
-- PASO 3: Actividad 4 — Contingencia simulada
-- ------------------------------------------------------------
-- 3.1 Preparar tabla de prueba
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
('ITEM-01',150.00,'VALIDO'),
('ITEM-02',240.50,'VALIDO'),
('ITEM-03',310.00,'VALIDO'),
('ITEM-04',95.50,'VALIDO');
GO

-- 3.2 Backup FULL y LOG previos a contingencia
BACKUP DATABASE [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_FULL_PreContingencia.bak'
WITH INIT, STATS = 10;
GO

BACKUP LOG [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_LOG_PreContingencia.trn'
WITH INIT, STATS = 10;
GO

-- Evidencia 1: Estado ANTES
SELECT 'ANTES' AS momento, COUNT(*) AS total_registros,
       SUM(MontoControl) AS suma_montos
FROM dbo.Contingencia_Prueba_PA4;

SELECT * FROM dbo.Contingencia_Prueba_PA4 ORDER BY IdRegistro;
GO

-- 3.3 Simular borrado accidental
DELETE FROM dbo.Contingencia_Prueba_PA4
WHERE CodigoItem IN ('ITEM-03','ITEM-04');
GO

-- Evidencia 2: Estado DESPUÉS del incidente
SELECT 'DESPUES_INCIDENTE' AS momento, COUNT(*) AS total_registros,
       SUM(MontoControl) AS suma_montos
FROM dbo.Contingencia_Prueba_PA4;

SELECT * FROM dbo.Contingencia_Prueba_PA4 ORDER BY IdRegistro;
GO

-- ------------------------------------------------------------
-- PASO 4: Restauración (FULL + LOG_PreContingencia)
-- ------------------------------------------------------------
USE master;
GO

ALTER DATABASE [CasoPractico_PA4] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

RESTORE DATABASE [CasoPractico_PA4]
FROM DISK = N'C:\SQLBackups\CasoPractico_PA4_FULL_PreContingencia.bak'
WITH NORECOVERY, REPLACE, STATS = 10;
GO

RESTORE LOG [CasoPractico_PA4]
FROM DISK = N'C:\SQLBackups\CasoPractico_PA4_LOG_PreContingencia.trn'
WITH RECOVERY, STATS = 10;
GO

ALTER DATABASE [CasoPractico_PA4] SET MULTI_USER;
GO

-- ------------------------------------------------------------
-- PASO 5: Verificación final (Actividad 4)
-- ------------------------------------------------------------
USE [CasoPractico_PA4];
GO

DBCC CHECKDB ([CasoPractico_PA4]) WITH NO_INFOMSGS;
GO

-- Evidencia 3: Estado FINAL recuperado
SELECT 'DESPUES_RESTAURACION' AS momento, COUNT(*) AS total_registros,
       SUM(MontoControl) AS suma_montos
FROM dbo.Contingencia_Prueba_PA4;

SELECT * FROM dbo.Contingencia_Prueba_PA4 ORDER BY IdRegistro;

-- Confirmar que ITEM-03 e ITEM-04 reaparecieron
SELECT CodigoItem, MontoControl, EstadoRegistro
FROM dbo.Contingencia_Prueba_PA4
WHERE CodigoItem IN ('ITEM-03','ITEM-04');
GO

-- Estado final de la base
SELECT name AS base_de_datos,
       state_desc AS estado_bd,
       recovery_model_desc AS modo_recuperacion
FROM sys.databases
WHERE name = N'CasoPractico_PA4';
GO

-- ============================================================
-- PRUEBAS DE VALIDACIÓN (ejecutar UNA POR UNA)
-- ============================================================

-- PRUEBA 1: Verificar modo de recuperación (debe ser FULL)
SELECT name, recovery_model_desc
FROM sys.databases
WHERE name = N'CasoPractico_PA4';

-- PRUEBA 2: Verificar integridad de la base (sin errores)
DBCC CHECKDB ([CasoPractico_PA4]) WITH NO_INFOMSGS;

-- PRUEBA 3: Verificar datos base - Clientes (debe ser 3)
SELECT COUNT(*) AS clientes FROM dbo.Clientes;

-- PRUEBA 4: Verificar datos base - Productos (debe ser 3)
SELECT COUNT(*) AS productos FROM dbo.Productos;

-- PRUEBA 5: Verificar datos base - Operaciones (debe ser 4)
SELECT COUNT(*) AS operaciones FROM dbo.Operaciones;

-- PRUEBA 6: Verificar tabla de contingencia restaurada (4 registros, 796.00)
SELECT COUNT(*) AS registros_contingencia,
       SUM(MontoControl) AS suma_montos
FROM dbo.Contingencia_Prueba_PA4;

-- PRUEBA 7: Verificar que ITEM-03 e ITEM-04 reaparecieron
SELECT * FROM dbo.Contingencia_Prueba_PA4
WHERE CodigoItem IN ('ITEM-03','ITEM-04');

-- PRUEBA 8: Historial de backups ejecutados
SELECT database_name, type, backup_finish_date, physical_device_name
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily bmf ON bs.media_set_id = bmf.media_set_id
WHERE database_name = N'CasoPractico_PA4'
ORDER BY backup_finish_date DESC;