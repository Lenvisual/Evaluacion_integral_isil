-- ============================================================
-- EF 30627 — PROGRAMACIÓN AVANZADA DE BASE DE DATOS
-- Solución integral: backups, contingencia, restauración
-- Base: CasoPractico_PA4
-- ============================================================

-- PASO 0: Crear base de datos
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

-- Modo de recuperación
ALTER DATABASE [CasoPractico_PA4] SET RECOVERY FULL;
GO
SELECT name, recovery_model_desc FROM sys.databases WHERE name = N'CasoPractico_PA4';
GO

-- Backups (FULL → DIFF → LOG)
BACKUP DATABASE [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_FULL.bak'
WITH INIT, STATS = 10;
GO

INSERT INTO dbo.Operaciones (ClienteID, ProductoID, Cantidad) VALUES (1,2,3);
GO

BACKUP DATABASE [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_DIFF.bak'
WITH DIFFERENTIAL, INIT, STATS = 10;
GO

UPDATE dbo.Productos SET Stock = Stock - 1 WHERE ProductoID = 1;
GO

BACKUP LOG [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_LOG.trn'
WITH INIT, STATS = 10;
GO

-- Contingencia simulada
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
VALUES ('ITEM-01',150.00,'VALIDO'),('ITEM-02',240.50,'VALIDO'),
       ('ITEM-03',310.00,'VALIDO'),('ITEM-04',95.50,'VALIDO');
GO

BACKUP DATABASE [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_FULL_PreContingencia.bak'
WITH INIT, STATS = 10;
GO

BACKUP LOG [CasoPractico_PA4]
TO DISK = N'C:\SQLBackups\CasoPractico_PA4_LOG_PreContingencia.trn'
WITH INIT, STATS = 10;
GO

-- Evidencia ANTES
SELECT 'ANTES' AS momento, COUNT(*) AS total_registros,
       SUM(MontoControl) AS suma_montos
FROM dbo.Contingencia_Prueba_PA4;
SELECT * FROM dbo.Contingencia_Prueba_PA4 ORDER BY IdRegistro;
GO

-- Simular borrado accidental
DELETE FROM dbo.Contingencia_Prueba_PA4 WHERE CodigoItem IN ('ITEM-03','ITEM-04');
GO

-- Evidencia DESPUÉS del incidente
SELECT 'DESPUES_INCIDENTE' AS momento, COUNT(*) AS total_registros,
       SUM(MontoControl) AS suma_montos
FROM dbo.Contingencia_Prueba_PA4;
SELECT * FROM dbo.Contingencia_Prueba_PA4 ORDER BY IdRegistro;
GO

-- Restauración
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

-- Verificación final
USE [CasoPractico_PA4];
GO
DBCC CHECKDB ([CasoPractico_PA4]) WITH NO_INFOMSGS;
GO
SELECT 'DESPUES_RESTAURACION' AS momento, COUNT(*) AS total_registros,
       SUM(MontoControl) AS suma_montos
FROM dbo.Contingencia_Prueba_PA4;
SELECT * FROM dbo.Contingencia_Prueba_PA4 ORDER BY IdRegistro;
SELECT CodigoItem, MontoControl, EstadoRegistro
FROM dbo.Contingencia_Prueba_PA4 WHERE CodigoItem IN ('ITEM-03','ITEM-04');
GO
SELECT name AS base_de_datos, state_desc AS estado_bd,
       recovery_model_desc AS modo_recuperacion
FROM sys.databases WHERE name = N'CasoPractico_PA4';
GO
