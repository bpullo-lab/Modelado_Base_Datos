IF DB_ID(N'TiendaYa360') IS NULL CREATE DATABASE [Pullo_Flores_Benjamin];
GO
USE [Pullo_Flores_Benjamin];
GO
IF OBJECT_ID('dbo.DETALLE_PEDIDO','U') IS NOT NULL DROP TABLE dbo.DETALLE_PEDIDO;
IF OBJECT_ID('dbo.PEDIDO','U') IS NOT NULL DROP TABLE dbo.PEDIDO;
IF OBJECT_ID('dbo.PRODUCTO','U') IS NOT NULL DROP TABLE dbo.PRODUCTO;
IF OBJECT_ID('dbo.CLIENTE','U') IS NOT NULL DROP TABLE dbo.CLIENTE;
IF OBJECT_ID('dbo.EMPLEADO','U') IS NOT NULL DROP TABLE dbo.EMPLEADO;
IF OBJECT_ID('dbo.CATEGORIA','U') IS NOT NULL DROP TABLE dbo.CATEGORIA;
GO

CREATE TABLE dbo.CATEGORIA (
    idCategoria     INT PRIMARY KEY,
    nombreCategoria NVARCHAR(60) NOT NULL,
    descripcion     NVARCHAR(150) NULL,
    activo          BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.PRODUCTO (
    idProducto     INT PRIMARY KEY,
    nombreProducto NVARCHAR(120) NOT NULL,
    idCategoria    INT NOT NULL REFERENCES dbo.CATEGORIA(idCategoria),
    costo          DECIMAL(12,2) NOT NULL,
    precio         DECIMAL(12,2) NOT NULL,
    stock          INT NOT NULL,
    estado         VARCHAR(20) NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT CK_PRODUCTO_PRECIO CHECK (precio > 0),
    CONSTRAINT CK_PRODUCTO_STOCK  CHECK (stock >= 0),
    CONSTRAINT CK_PRODUCTO_ESTADO CHECK (estado IN ('ACTIVO','DESCONTINUADO'))
);

CREATE TABLE dbo.CLIENTE (
    idCliente     INT PRIMARY KEY,
    nombre        NVARCHAR(60) NOT NULL,
    apellido      NVARCHAR(60) NOT NULL,
    ciudad        NVARCHAR(50) NULL,
    correo        NVARCHAR(120) NOT NULL,
    fechaRegistro DATE NOT NULL,
    segmento      VARCHAR(20) NOT NULL DEFAULT 'Regular',
    CONSTRAINT UQ_CLIENTE_CORREO UNIQUE (correo)
);

CREATE TABLE dbo.EMPLEADO (
    idEmpleado   INT PRIMARY KEY,
    nombre       NVARCHAR(60) NOT NULL,
    apellido     NVARCHAR(60) NOT NULL,
    cargo        VARCHAR(30) NOT NULL,
    fechaIngreso DATE NOT NULL,
    sueldo       DECIMAL(12,2) NOT NULL
);

CREATE TABLE dbo.PEDIDO (
    idPedido    INT PRIMARY KEY,
    idCliente   INT NOT NULL REFERENCES dbo.CLIENTE(idCliente),
    idEmpleado  INT NOT NULL REFERENCES dbo.EMPLEADO(idEmpleado),
    fechaPedido DATE NOT NULL,
    estado      VARCHAR(20) NOT NULL DEFAULT 'Pendiente',
    canal       VARCHAR(20) NOT NULL,
    CONSTRAINT CK_PEDIDO_ESTADO CHECK (estado IN ('Pendiente','Enviado','Entregado','Cancelado'))
);

CREATE TABLE dbo.DETALLE_PEDIDO (
    idDetalle      INT PRIMARY KEY,
    idPedido       INT NOT NULL REFERENCES dbo.PEDIDO(idPedido),
    idProducto     INT NOT NULL REFERENCES dbo.PRODUCTO(idProducto),
    cantidad       INT NOT NULL,
    precioUnitario DECIMAL(12,2) NOT NULL,
    descuento      DECIMAL(12,2) NOT NULL DEFAULT 0,
    CONSTRAINT CK_DETALLE_CANTIDAD CHECK (cantidad > 0)
);
GO

PRINT 'Base TiendaYa360 creada. Ejecuta ahora 02_cargar_datos_TiendaYa360.sql';

--Datos iniciales del material 

USE Pullo_Flores_Benjamin;
GO
SELECT 'CATEGORIA' AS Tabla, COUNT(*) AS Filas FROM [dbo].[CATEGORIA]
UNION ALL SELECT 'PRODUCTO', COUNT(*) FROM [dbo].[PRODUCTO]
UNION ALL SELECT 'CLIENTE', COUNT(*) FROM [dbo].[CLIENTE]
UNION ALL SELECT 'EMPLEADO', COUNT(*) FROM [dbo].[EMPLEADO]
UNION ALL SELECT 'PEDIDO', COUNT(*) FROM [dbo].[PEDIDO]
UNION ALL SELECT 'DETALLE_PEDIDO', COUNT(*) FROM [dbo].[DETALLE_PEDIDO];
GO

--Proyecto 150 minutos
--Fase 1: Modelo y DDL 

USE Pullo_Flores_Benjamin;
GO

ALTER TABLE dbo.PRODUCTO
ADD CONSTRAINT CK_PRODUCTO_PRECIO_MAYOR_COSTO CHECK (precio > costo);

ALTER TABLE dbo.PRODUCTO
ADD garantiaMeses INT NOT NULL CONSTRAINT DF_PRODUCTO_GARANTIA DEFAULT (12);

INSERT INTO dbo.PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado, garantiaMeses)
VALUES (9901, N'Prueba Precio Invalido', 15, 100.00, 90.00, 5, 'ACTIVO', 12);

INSERT INTO dbo.CLIENTE (idCliente, nombre, apellido, ciudad, correo, fechaRegistro, segmento)
VALUES (9901, N'Test', N'Duplicado', N'Lima', N'cliente001@tiendaya.pe', '2026-12-01', 'Regular');

--Fase 2:DML y calidad de datos 

INSERT INTO dbo.CATEGORIA (idCategoria, nombreCategoria, descripcion, activo)
VALUES (16, N'Perifericos Gamer', N'Teclados, mouse, headsets y alfombrillas', 1);

SELECT * FROM [dbo].[CATEGORIA]
SELECT * FROM [dbo].[PRODUCTO]

INSERT INTO dbo.PRODUCTO (idProducto, nombreProducto, idCategoria, costo, precio, stock, estado, garantiaMeses)
VALUES
    (46, N'Laptop Ryzen 7 16GB 512GB', 15, 2400.00, 2999.00, 15, 'ACTIVO', 24),
    (47, N'Monitor IPS 27 FHD 165Hz', 15, 620.00, 849.00, 20, 'ACTIVO', 24),
    (48, N'Teclado Mecanico RGB Switch Red', 16, 140.00, 219.00, 30, 'ACTIVO', 12),
    (49, N'Mouse Inalambrico 26000 DPI', 16, 95.00, 159.00, 40, 'ACTIVO', 12),
    (50, N'SSD NVMe 1TB Gen4', 15, 210.00, 299.00, 25, 'ACTIVO', 36);

--Simulacion de venta 

SELECT idProducto, nombreProducto, stock AS stock_antes
FROM dbo.PRODUCTO
WHERE idProducto IN (46, 48, 49);

UPDATE dbo.PRODUCTO SET stock = stock - 2 WHERE idProducto = 46;
UPDATE dbo.PRODUCTO SET stock = stock - 5 WHERE idProducto = 48;
UPDATE dbo.PRODUCTO SET stock = stock - 3 WHERE idProducto = 49;

SELECT idProducto, nombreProducto, stock AS stock_despues
FROM dbo.PRODUCTO
WHERE idProducto IN (46, 48, 49);

--Correccion de nombre
SELECT nombre
FROM [dbo].[CLIENTE] --7:Lucia/23:Luis

SELECT idCliente,
       CONCAT('[', nombre, ']') AS nombre_antes
FROM dbo.CLIENTE
WHERE idCliente IN (7, 23);

UPDATE dbo.CLIENTE
SET nombre   = LTRIM(RTRIM(nombre))
WHERE idCliente IN (7, 23);

SELECT idCliente,
       CONCAT('[', nombre, ']') AS nombre_despues
FROM dbo.CLIENTE
WHERE idCliente IN (7, 23);

--Delete por control
SELECT *
FROM [dbo].[CLIENTE]

INSERT INTO dbo.CLIENTE (idCliente, nombre, apellido, ciudad, correo, fechaRegistro, segmento)
VALUES (9999, N'Usuario', N'Prueba', N'Lima', N'prueba.borrar@tiendaya.pe', '2026-12-19', 'Nuevo');

SELECT * FROM dbo.CLIENTE WHERE idCliente = 9999;

DELETE FROM dbo.CLIENTE WHERE idCliente = 9999;

SELECT * FROM dbo.CLIENTE WHERE idCliente = 9999;

--Fase 3: Select Avanzado

SELECT *
from [dbo].[PRODUCTO]

SELECT idProducto, nombreProducto, idCategoria, precio, garantiaMeses,
       CASE
           WHEN precio < 100  THEN 'ECONOMICO'
           WHEN precio <= 500 THEN 'MEDIO'
           ELSE 'PREMIUM'
       END AS segmentoPrecio
FROM dbo.PRODUCTO
WHERE estado = 'ACTIVO'
  AND idCategoria IN (9, 15, 16)
ORDER BY precio DESC;

SELECT idProducto, nombreProducto, stock, precio, estado
FROM dbo.PRODUCTO
WHERE precio BETWEEN 100 AND 900
  AND (stock <= 12 OR estado = 'DESCONTINUADO');

SELECT idProducto, nombreProducto, precio, stock
FROM dbo.PRODUCTO
WHERE nombreProducto LIKE '%Laptop%'
   OR nombreProducto LIKE '%SSD%'
   OR nombreProducto LIKE '%Monitor%';

SELECT *
from [dbo].[CLIENTE]

SELECT idCliente, nombre, apellido, ciudad, segmento, fechaRegistro
FROM dbo.CLIENTE
WHERE segmento = 'VIP'
  AND ciudad IN ('Lima', 'Arequipa', 'Cusco')
  AND fechaRegistro >= '2025-01-01';

SELECT *
from [dbo].[PEDIDO]

SELECT idPedido, idCliente, fechaPedido, canal, estado,
       CASE
           WHEN estado = 'Entregado' THEN 'INGRESO_CONFIRMADO'
           WHEN estado IN ('Pendiente', 'Enviado') THEN 'EN_CURSO'
           ELSE 'PERDIDA_OPERATIVA'
       END AS impactoFinanciero
FROM dbo.PEDIDO
WHERE (canal = 'Web' OR canal = 'App')
  AND fechaPedido >= '2026-01-01';

--Fase 4:  JOIN e Índices

SELECT p.idProducto,
       p.nombreProducto,
       c.nombreCategoria,
       dp.idPedido,
       dp.cantidad,
       dp.precioUnitario,
       dp.descuento,
       (dp.cantidad * dp.precioUnitario - dp.descuento) AS importeNeto
FROM dbo.DETALLE_PEDIDO dp
INNER JOIN dbo.PRODUCTO p  ON dp.idProducto = p.idProducto
INNER JOIN dbo.CATEGORIA c ON p.idCategoria = c.idCategoria;

SELECT cl.idCliente,
       cl.nombre,
       cl.apellido,
       cl.ciudad,
       COUNT(pe.idPedido) AS totalPedidos
FROM dbo.CLIENTE cl
LEFT JOIN dbo.PEDIDO pe ON cl.idCliente = pe.idCliente
GROUP BY cl.idCliente, cl.nombre, cl.apellido, cl.ciudad
ORDER BY totalPedidos ASC, cl.idCliente;

SELECT c.idCategoria,
       c.nombreCategoria,
       COUNT(p.idProducto) AS totalProductos
FROM dbo.CATEGORIA c
LEFT JOIN dbo.PRODUCTO p ON c.idCategoria = p.idCategoria
GROUP BY c.idCategoria, c.nombreCategoria
ORDER BY totalProductos ASC, c.idCategoria;

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT idDetalle, idPedido, idProducto, cantidad, precioUnitario, descuento
FROM dbo.DETALLE_PEDIDO
WHERE idProducto = 23;

CREATE NONCLUSTERED INDEX IX_DETALLE_PEDIDO_idProducto
ON dbo.DETALLE_PEDIDO (idProducto)
INCLUDE (idPedido, cantidad, precioUnitario, descuento);

SELECT idDetalle, idPedido, idProducto, cantidad, precioUnitario, descuento
FROM dbo.DETALLE_PEDIDO
WHERE idProducto = 23;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

--Fase 5: Subconsultas y funciones

SELECT cl.idCliente, cl.nombre, cl.apellido, cl.ciudad
FROM dbo.CLIENTE cl
WHERE EXISTS (
    SELECT 1
    FROM dbo.PEDIDO pe
    WHERE pe.idCliente = cl.idCliente
      AND pe.estado = 'Entregado'
);

SELECT p.idProducto, p.nombreProducto, p.estado, p.stock
FROM dbo.PRODUCTO p
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.DETALLE_PEDIDO dp
    INNER JOIN dbo.PEDIDO pe ON dp.idPedido = pe.idPedido
    WHERE dp.idProducto = p.idProducto
      AND pe.fechaPedido >= DATEADD(DAY, -90, GETDATE())
);

SELECT idCliente,
       UPPER(CONCAT(LTRIM(RTRIM(nombre)), ' ', LTRIM(RTRIM(apellido)))) AS nombreCompletoNormalizado,
       correo
FROM dbo.CLIENTE;

SELECT idPedido,
       idCliente,
       CONVERT(VARCHAR(10), fechaPedido, 103) AS fechaPedido_DDMMAAAA,
       estado
FROM dbo.PEDIDO;

--Fase 6: Vista consolidada

CREATE OR ALTER VIEW dbo.vw_Pullo_Flores_Benjamin
AS
SELECT
    pe.idPedido,
    dp.idDetalle,
    p.idProducto,
    p.nombreProducto,
    c.idCategoria,
    c.nombreCategoria,
    cl.idCliente,
    cl.ciudad,
    cl.segmento,
    pe.fechaPedido,
    pe.estado,
    pe.canal,
    dp.cantidad,
    dp.precioUnitario,
    dp.descuento,
    CAST((dp.cantidad * dp.precioUnitario) - dp.descuento AS DECIMAL(14,2)) AS importe
FROM dbo.DETALLE_PEDIDO dp
INNER JOIN dbo.PEDIDO pe     ON dp.idPedido = pe.idPedido
INNER JOIN dbo.CLIENTE cl    ON pe.idCliente = cl.idCliente
INNER JOIN dbo.PRODUCTO p    ON dp.idProducto = p.idProducto
INNER JOIN dbo.CATEGORIA c   ON p.idCategoria = c.idCategoria;


SELECT TOP 20 * FROM dbo.vw_Pullo_Flores_Benjamin 
ORDER BY idPedido, idDetalle;


--Fase 7: Dashboard en Power B