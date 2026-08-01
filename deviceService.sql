/* ============================================================
   OBLIGATORIO BASE DE DATOS 2 — Sistema de reparaciones (DeviceService)
   Universidad ORT Uruguay
   Autores: Facundo Dide, Richard Osorio

   Script corregido y consolidado. Cambios respecto a la entrega
   original (ver README para el detalle de cada corrección):
     - Se agregan las tablas HistoricoReparacion y
       HistoricoEliminacionReparaciones, que los triggers usaban
       pero nunca se habían creado (los triggers fallaban al
       dispararse).
     - Agregado GO entre los dos CREATE TRIGGER (batch inválido
       sin esto).
     - Agregado GO antes de CREATE FUNCTION (mismo motivo).
     - Corregido un comentario mal cerrado dentro de la función
       (dejaba código suelto fuera del comentario).
     - CREATE VIEW en vez de ALTER VIEW (la vista nunca existía).
     - Consulta 1 corregida para calcular control de calidad y
       reparaciones >$100 por producto (antes eran globales, no
       correlacionados con cada producto).
     - Agregada FK de Repara.IdEmpQA a Empleado.
     - Consultas 2 y 4 ahora muestran los datos completos pedidos
       por la letra (antes solo mostraban el id y el conteo).
   ============================================================ */

USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'DeviceService')
BEGIN
    ALTER DATABASE DeviceService SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DeviceService;
END
GO

CREATE DATABASE DeviceService;
GO
USE DeviceService;
GO

-- ------------------------------------------------------------
-- DDL
-- ------------------------------------------------------------

CREATE TABLE Empleado (
    IdEmp     INT IDENTITY NOT NULL,
    NomEmp    VARCHAR(30) NOT NULL,
    FchNacEmp DATE NOT NULL,
    SueldoEmp MONEY,
    TipoEmp   CHAR(1) NOT NULL,
    CONSTRAINT pk_Empleado PRIMARY KEY (IdEmp),
    CONSTRAINT ck_TipoEmp CHECK (TipoEmp IN ('T', 'C'))
);
GO

CREATE TABLE Producto (
    IdProd  INT IDENTITY NOT NULL,
    DscProd VARCHAR(30) NOT NULL,
    StkProd INT,
    CostoProd MONEY,
    CONSTRAINT pk_Producto PRIMARY KEY (IdProd)
);
GO

CREATE TABLE Unidad (
    NumSerie CHARACTER(10) NOT NULL,
    IdProd   INT NOT NULL,
    FchFab   DATE,
    FchVto   DATE,
    CONSTRAINT pk_Unidad PRIMARY KEY (NumSerie, IdProd),
    CONSTRAINT fk_ProdUnidad FOREIGN KEY (IdProd) REFERENCES Producto (IdProd)
);
GO

CREATE TABLE Repara (
    IdRepara   INT IDENTITY NOT NULL,
    NumSerie   CHARACTER(10) NOT NULL,
    IdProd     INT NOT NULL,
    IdEmp      INT NOT NULL,
    FchRepara  DATETIME NOT NULL,
    CostoRepara MONEY,
    StsRepara  VARCHAR(20) DEFAULT 'Iniciado',
    IdEmpQA    INT,
    CONSTRAINT pk_Repara PRIMARY KEY (IdRepara),
    CONSTRAINT uk_Repara UNIQUE (NumSerie, IdProd, IdEmp, FchRepara),
    CONSTRAINT ck_StsRepara CHECK (StsRepara IN ('Iniciado', 'En testing', 'Terminado', 'Cancelado')),
    CONSTRAINT fk_UnidadRepara FOREIGN KEY (NumSerie, IdProd) REFERENCES Unidad (NumSerie, IdProd),
    CONSTRAINT fk_Empleado FOREIGN KEY (IdEmp) REFERENCES Empleado (IdEmp),
    -- Antes no existía: nada garantizaba que IdEmpQA fuera un empleado real
    CONSTRAINT fk_EmpleadoQA FOREIGN KEY (IdEmpQA) REFERENCES Empleado (IdEmp)
);
GO

-- Antes no existían: los triggers de más abajo insertan acá,
-- pero las tablas nunca se habían creado en la entrega original.
CREATE TABLE HistoricoReparacion (
    IdHistorico    INT IDENTITY NOT NULL,
    IdRepara       INT NOT NULL,
    NumSerie       CHARACTER(10) NOT NULL,
    IdProd         INT NOT NULL,
    EstadoAnterior VARCHAR(20),
    EstadoNuevo    VARCHAR(20),
    FchCambio      DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT pk_HistoricoReparacion PRIMARY KEY (IdHistorico)
);
GO

CREATE TABLE HistoricoEliminacionReparaciones (
    IdHistorico    INT IDENTITY NOT NULL,
    IdRepara       INT NOT NULL,
    NumSerie       CHARACTER(10) NOT NULL,
    IdProd         INT NOT NULL,
    StsRepara      VARCHAR(20),
    FchEliminacion DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT pk_HistoricoEliminacionReparaciones PRIMARY KEY (IdHistorico)
);
GO

-- ------------------------------------------------------------
-- DML — datos de ejemplo
-- ------------------------------------------------------------

INSERT INTO Producto (DscProd, StkProd, CostoProd) VALUES
('Smartphone X1', 50, 350),
('Tablet Z5', 30, 420),
('Laptop Pro 15', 20, 1200),
('Smartwatch Q2', 70, 150),
('Router Ultra', 45, 180),
('Cámara HD', 25, 500),
('Monitor 24"', 40, 230),
('Teclado Mecánico', 100, 80),
('Impresora Láser', 15, 400),
('Auriculares BT', 60, 110);
GO

INSERT INTO Unidad (NumSerie, IdProd, FchFab, FchVto) VALUES
('SNX100001', 1, '2025-01-10', '2030-01-10'),
('SNZ500002', 2, '2025-02-05', '2030-02-05'),
('SNL150003', 3, '2025-01-20', '2030-01-20'),
('SNQ200004', 4, '2025-02-28', '2030-02-28'),
('SNRT50005', 5, '2025-03-01', '2030-03-01'),
('SNHD60006', 6, '2025-01-15', '2030-01-15'),
('SNM240007', 7, '2025-02-10', '2030-02-10'),
('SNKM80008', 8, '2025-01-18', '2030-01-18'),
('SNIL90009', 9, '2025-02-25', '2030-02-25'),
('SNAB10010', 10, '2025-03-05', '2030-03-05');
GO

INSERT INTO Empleado (NomEmp, FchNacEmp, SueldoEmp, TipoEmp) VALUES
('Ana Pérez', '1985-03-12', 45000, 'T'),
('Juan López', '1990-07-05', 30000, 'T'),
('María Gómez', '1982-11-20', 52000, 'C'),
('Carlos Díaz', '1978-02-28', 25000, 'T'),
('Laura Fernández', '1995-06-15', 38000, 'T'),
('Pedro Martínez', '1988-09-09', 53000, 'C'),
('Sofía Ruiz', '1992-12-10', 42000, 'T'),
('Miguel Torres', '1980-05-25', 48000, 'T'),
('Elena Silva', '1983-10-30', 51000, 'C'),
('Diego Ramos', '1991-04-18', 39000, 'T');
GO

INSERT INTO Repara (NumSerie, IdProd, IdEmp, FchRepara, CostoRepara, StsRepara, IdEmpQA) VALUES
('SNZ500002', 2, 10, '2025-03-22T15:00:00', 110, 'Terminado', 9),
('SNX100001', 1, 2, '2025-03-22T10:00:00', 80, 'En testing', NULL),
('SNX100001', 1, 4, '2025-03-26T11:05:00', 130, 'Terminado', 6),
('SNZ500002', 2, 1, '2025-03-22T15:00:00', 110, 'Terminado', 9),
('SNZ500002', 2, 5, '2025-03-23T09:30:00', 95, 'Iniciado', NULL),
('SNL150003', 3, 1, '2025-03-25T16:45:00', 310, 'En testing', 3),
('SNQ200004', 4, 7, '2025-03-27T12:20:00', 120, 'Terminado', 6),
('SNRT50005', 5, 8, '2025-03-28T10:15:00', 210, 'Terminado', NULL),
('SNHD60006', 6, 10, '2025-03-29T14:50:00', 95, 'Iniciado', 9),
('SNM240007', 7, 6, '2025-03-30T11:05:00', 160, 'En testing', NULL),
('SNKM80008', 8, 4, '2025-03-31T09:40:00', 70, 'Terminado', NULL);
GO

INSERT INTO Repara (NumSerie, IdProd, IdEmp, FchRepara, CostoRepara, StsRepara, IdEmpQA) VALUES
('SNX100001', 1, 1, '2025-04-01T10:00:00', 90, 'Terminado', 6),
('SNZ500002', 2, 1, '2025-04-01T11:00:00', 100, 'Terminado', 9),
('SNL150003', 3, 1, '2025-04-01T12:00:00', 120, 'Terminado', 3),
('SNQ200004', 4, 1, '2025-04-01T13:00:00', 110, 'Terminado', 3),
('SNRT50005', 5, 1, '2025-04-01T14:00:00', 95, 'Terminado', 9),
('SNHD60006', 6, 1, '2025-04-01T15:00:00', 80, 'Terminado', 6),
('SNM240007', 7, 1, '2025-04-01T16:00:00', 140, 'Terminado', 3),
('SNKM80008', 8, 1, '2025-04-01T17:00:00', 75, 'Terminado', 9),
('SNIL90009', 9, 1, '2025-04-01T18:00:00', 130, 'Terminado', 6),
('SNAB10010', 10, 1, '2025-04-01T19:00:00', 160, 'Terminado', 3);
GO

-- ------------------------------------------------------------
-- Índices
-- ------------------------------------------------------------

CREATE INDEX idx_Repara_IdEmpQA ON Repara (IdEmpQA);
CREATE INDEX idx_Repara_IdEmp ON Repara (IdEmp);
GO

-- ------------------------------------------------------------
-- Consultas
-- ------------------------------------------------------------

-- 1. Para todos los productos, código y descripción, cantidad de
--    reparaciones con y sin control de calidad, y cantidad con costo > $100.
--    (Corregida: antes las subconsultas no filtraban por producto)
SELECT
    p.IdProd,
    p.DscProd,
    (SELECT COUNT(*) FROM Repara r WHERE r.IdProd = p.IdProd AND r.IdEmpQA IS NOT NULL) AS Con_Control_Calidad,
    (SELECT COUNT(*) FROM Repara r WHERE r.IdProd = p.IdProd AND r.IdEmpQA IS NULL) AS Sin_Control_Calidad,
    (SELECT COUNT(*) FROM Repara r WHERE r.IdProd = p.IdProd AND r.CostoRepara > 100) AS MayoresA100
FROM Producto p
ORDER BY p.IdProd;
GO

-- 2. Empleado con mayor cantidad de reparaciones realizadas
--    (Corregida: antes solo mostraba el id, no "los datos" del empleado)
SELECT TOP 1
    e.IdEmp, e.NomEmp, e.FchNacEmp, e.SueldoEmp, e.TipoEmp,
    COUNT(*) AS CantReparaciones
FROM Repara r
JOIN Empleado e ON e.IdEmp = r.IdEmp
WHERE r.StsRepara = 'Terminado'
GROUP BY e.IdEmp, e.NomEmp, e.FchNacEmp, e.SueldoEmp, e.TipoEmp
ORDER BY CantReparaciones DESC;
GO

-- 3. Datos del producto y costo total de reparaciones, solo productos > $200
SELECT p.IdProd, p.DscProd, p.StkProd, p.CostoProd, SUM(r.CostoRepara) AS TotalReparaciones
FROM Producto p
JOIN Repara r ON r.IdProd = p.IdProd
GROUP BY p.IdProd, p.DscProd, p.StkProd, p.CostoProd
HAVING SUM(r.CostoRepara) > 200;
GO

-- 4. Datos del producto más reparado
--    (Corregida: antes solo mostraba el id, no "los datos" del producto)
SELECT TOP 1
    p.IdProd, p.DscProd, p.StkProd, p.CostoProd,
    COUNT(*) AS CantReparaciones
FROM Repara r
JOIN Producto p ON r.IdProd = p.IdProd
WHERE r.StsRepara = 'Terminado'
GROUP BY p.IdProd, p.DscProd, p.StkProd, p.CostoProd
ORDER BY CantReparaciones DESC;
GO

-- 5. Costo total de reparaciones por empleado y un resumen general
SELECT
    e.IdEmp, e.NomEmp,
    SUM(r.CostoRepara) AS TotalEmpleado,
    (SELECT SUM(r2.CostoRepara) FROM Repara r2 WHERE r2.StsRepara = 'Terminado') AS TotalGeneral
FROM Repara r
JOIN Empleado e ON e.IdEmp = r.IdEmp
WHERE r.StsRepara = 'Terminado'
GROUP BY e.IdEmp, e.NomEmp;
GO

-- 6. Empleados técnicos que repararon todos los productos
SELECT r.IdEmp, e.NomEmp
FROM Repara r
JOIN Empleado e ON e.IdEmp = r.IdEmp
WHERE e.TipoEmp = 'T'
  AND r.StsRepara = 'Terminado'
GROUP BY r.IdEmp, e.NomEmp
HAVING COUNT(DISTINCT r.IdProd) = (SELECT COUNT(*) FROM Producto);
GO

-- 7. Información detallada de empleados: nivel salarial, categoría,
--    cantidad de reparaciones, ordenado por sueldo y reparaciones desc.
--    Rangos elegidos: bajo < 40000, medio 40000-49999, alto >= 50000.
SELECT
    E.IdEmp, E.NomEmp, E.SueldoEmp,
    CASE
        WHEN E.SueldoEmp >= 50000 THEN 'Alto'
        WHEN E.SueldoEmp BETWEEN 40000 AND 49999 THEN 'Medio'
        ELSE 'Bajo'
    END AS NivelSalarial,
    CASE
        WHEN E.TipoEmp = 'T' AND E.SueldoEmp >= 50000 THEN 'Senior Tiempo Completo'
        WHEN E.TipoEmp = 'T' AND E.SueldoEmp BETWEEN 40000 AND 49999 THEN 'Junior Tiempo Completo'
        WHEN E.TipoEmp = 'C' AND E.SueldoEmp BETWEEN 30000 AND 39999 THEN 'Experimentado Contratado'
        ELSE 'Junior Contratado'
    END AS CategoriaEmpleado,
    COUNT(R.IdRepara) AS CantReparaciones
FROM Empleado E
INNER JOIN Repara R ON E.IdEmp = R.IdEmp
GROUP BY E.IdEmp, E.NomEmp, E.SueldoEmp, E.TipoEmp
ORDER BY E.SueldoEmp DESC, COUNT(R.IdRepara) DESC;
GO

-- ------------------------------------------------------------
-- T-SQL: procedimiento almacenado
-- ------------------------------------------------------------

CREATE PROCEDURE sp_RegistrarReparacion
    @NumSerie CHAR(10),
    @IdProd INT,
    @IdEmp INT,
    @CostoRepara MONEY
AS
BEGIN
    DECLARE @existeUnidad INT
    DECLARE @existeEmpleado INT
    DECLARE @reparacionHoy INT

    -- Validar existencia de la unidad
    SELECT @existeUnidad = COUNT(*)
    FROM Unidad
    WHERE NumSerie = @NumSerie AND IdProd = @IdProd

    IF @existeUnidad = 0
    BEGIN
        PRINT 'Error: La unidad no existe.'
        RETURN
    END

    -- Validar existencia del empleado
    SELECT @existeEmpleado = COUNT(*)
    FROM Empleado
    WHERE IdEmp = @IdEmp

    IF @existeEmpleado = 0
    BEGIN
        PRINT 'Error: El empleado no existe.'
        RETURN
    END

    -- Validar que no se haya registrado otra reparación hoy para la misma unidad por el mismo empleado
    SELECT @reparacionHoy = COUNT(*)
    FROM Repara
    WHERE NumSerie = @NumSerie AND IdProd = @IdProd
      AND IdEmp = @IdEmp
      AND CONVERT(DATE, FchRepara) = CONVERT(DATE, GETDATE())

    IF @reparacionHoy > 0
    BEGIN
        PRINT 'Error: Ya existe una reparación registrada hoy por este empleado para esta unidad.'
        RETURN
    END

    -- Validar que el costo no sea negativo
    IF @CostoRepara < 0
    BEGIN
        PRINT 'Error: El costo de reparación no puede ser negativo.'
        RETURN
    END

    INSERT INTO Repara (NumSerie, IdProd, IdEmp, FchRepara, CostoRepara, StsRepara)
    VALUES (@NumSerie, @IdProd, @IdEmp, GETDATE(), @CostoRepara, 'Iniciado')

    PRINT 'Reparacion registrada.'
END
GO

EXEC sp_RegistrarReparacion
    @NumSerie = 'SNX100001',
    @IdProd = 1,
    @IdEmp = 4,
    @CostoRepara = 150;
GO

SELECT * FROM Repara;
GO

-- ------------------------------------------------------------
-- T-SQL: función escalar
-- ------------------------------------------------------------

CREATE FUNCTION fn_CalcularTiempoReparacion
(
    @NumSerie CHAR(10),
    @IdProd INT
)
RETURNS INT
AS
BEGIN
    DECLARE @TotalDias INT

    -- Contar los días únicos de reparación
    SELECT @TotalDias = COUNT(DISTINCT CONVERT(DATE, FchRepara))
    FROM Repara
    WHERE NumSerie = @NumSerie AND IdProd = @IdProd

    IF @TotalDias = 0
    BEGIN
        RETURN NULL
    END

    RETURN @TotalDias
END
GO

SELECT dbo.fn_CalcularTiempoReparacion('SNX100001', 1) AS DiasReparados;
GO

-- ------------------------------------------------------------
-- Triggers
-- ------------------------------------------------------------

CREATE TRIGGER trg_ControlEstadoReparacion
ON Repara
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO HistoricoReparacion (IdRepara, NumSerie, IdProd, EstadoAnterior, EstadoNuevo)
    SELECT i.IdRepara, i.NumSerie, i.IdProd, d.StsRepara, i.StsRepara
    FROM inserted i
    JOIN deleted d ON i.IdRepara = d.IdRepara
    WHERE i.StsRepara != d.StsRepara
      AND (i.StsRepara = 'Terminado' OR i.StsRepara = 'Cancelado');
END;
GO

CREATE TRIGGER trg_PrevenirEliminacionReparaciones
ON Repara
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT * FROM deleted WHERE StsRepara = 'Terminado' OR StsRepara = 'En testing')
    BEGIN
        INSERT INTO HistoricoEliminacionReparaciones (IdRepara, NumSerie, IdProd, StsRepara)
        SELECT IdRepara, NumSerie, IdProd, StsRepara
        FROM deleted;

        DELETE Repara
        FROM Repara r
        JOIN deleted d ON r.IdRepara = d.IdRepara;
    END
END;
GO

-- Ver cuántos registros hay antes
SELECT * FROM HistoricoReparacion;
GO

-- Cambiar una reparación de 'Iniciado' a 'Terminado' (dispara trg_ControlEstadoReparacion)
UPDATE Repara
SET StsRepara = 'Terminado'
WHERE IdRepara = 2; -- Este tenía estado 'Iniciado'
GO

-- Ver que el trigger haya registrado el cambio
SELECT * FROM HistoricoReparacion;
GO

-- ------------------------------------------------------------
-- Vistas
-- ------------------------------------------------------------

CREATE VIEW vw_ReparacionesActivas
AS
SELECT r.IdRepara, r.NumSerie, r.IdProd, p.DscProd, e.NomEmp, r.FchRepara, r.StsRepara
FROM Repara r
INNER JOIN Producto p ON r.IdProd = p.IdProd
INNER JOIN Empleado e ON r.IdEmp = e.IdEmp
WHERE r.StsRepara = 'Iniciado' OR r.StsRepara = 'En testing';
GO

SELECT * FROM vw_ReparacionesActivas;
GO
